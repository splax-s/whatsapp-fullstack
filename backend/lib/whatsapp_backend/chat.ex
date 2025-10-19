defmodule WhatsappBackend.Chat do
  @moduledoc "Conversation, messaging, and reaction handling powered by Cassandra."

  alias WhatsappBackend.Security.{Encryption, KeyManager}
  alias WhatsappBackend.Cassandra.Cluster
  alias WhatsappBackend.Chat.{MessageIndex, MessageReaction, StarredMessage, PinnedChat}
  alias WhatsappBackend.{Repo, Users}
  alias WhatsappBackend.Redis.Presence
  alias WhatsappBackendWeb.Endpoint
  import Ecto.Query

  @message_table "messages_by_chat"
  @group_table "group_messages_by_group"

  def send_message(%Users.User{id: sender_id} = _sender, params) do
    chat_id = chat_identifier(params)
    message_id = Ecto.UUID.generate()
    message_type = parse_message_type(params["type"])
    content = params["content"]
    timestamp = DateTime.utc_now()
    payload = build_payload(chat_id, message_id, sender_id, content, message_type, timestamp, message_scope(params, chat_id))

    Repo.transaction(fn ->
      persist_to_cassandra(payload, params)
      persist_to_index(payload)
      broadcast_message(chat_id, payload, params)
    end)

    {:ok, %{message_id: message_id, chat_id: chat_id, timestamp: timestamp}}
  end

  def load_chat_history(chat_id, opts \\ []) do
    limit = Keyword.get(opts, :limit, 50)
    conn = Cluster.connection()

    {table, partition_column} = table_for_chat(chat_id)

    query =
      Xandra.prepare!(conn, "SELECT message_id, sender_id, content, type, timestamp, status FROM #{table} WHERE #{partition_column} = ? LIMIT ?")

    params = [chat_id, limit]

    case Xandra.execute(conn, query, params) do
      {:ok, %Xandra.Page{} = page} ->
        page
        |> Enum.map(&decode_payload(&1, chat_id))
        |> Enum.sort_by(& &1.timestamp, {:desc, DateTime})

      {:error, reason} ->
        raise "Failed to load chat history: #{inspect(reason)}"
    end
  end

  def mark_read(%Users.User{id: user_id}, chat_id, message_ids) when is_list(message_ids) do
    Enum.each(message_ids, fn message_id ->
      from(mi in MessageIndex, where: mi.message_id == ^message_id)
      |> Repo.update_all(set: [status: :seen])

      Endpoint.broadcast("chat:#{chat_id}", "message_seen", %{message_id: message_id, user_id: user_id})
    end)

    :ok
  end

  def react_to_message(%Users.User{id: user_id}, chat_id, message_id, reaction) do
    with :ok <- ensure_membership(user_id, chat_id) do
      reaction_atom = parse_reaction(reaction)

      attrs = %{
        message_id: message_id,
        chat_id: chat_id,
        user_id: user_id,
        reaction: reaction_atom
      }

      %MessageReaction{}
      |> MessageReaction.changeset(attrs)
      |> Repo.insert(on_conflict: {:replace, [:reaction]}, conflict_target: [:message_id, :user_id])
      |> case do
        {:ok, record} ->
          Endpoint.broadcast("chat:#{chat_id}", "reaction_added", %{message_id: message_id, user_id: user_id, reaction: reaction_atom})
          {:ok, record}

        {:error, changeset} -> {:error, changeset}
      end
    end
  end

  def remove_reaction(%Users.User{id: user_id}, chat_id, message_id) do
    with :ok <- ensure_membership(user_id, chat_id) do
      case Repo.one(from mr in MessageReaction, where: mr.message_id == ^message_id and mr.user_id == ^user_id and mr.chat_id == ^chat_id) do
        nil -> :ok
        reaction ->
          Repo.delete(reaction)
          Endpoint.broadcast("chat:#{reaction.chat_id}", "reaction_removed", %{message_id: message_id, user_id: user_id})
          :ok
      end
    end
  end

  def list_reactions(message_id) do
    Repo.all(from mr in MessageReaction, where: mr.message_id == ^message_id)
  end

  def star_message(%Users.User{id: user_id}, chat_id, message_id) do
    with :ok <- ensure_membership(user_id, chat_id) do
      attrs = %{message_id: message_id, chat_id: chat_id, user_id: user_id}

      %StarredMessage{}
      |> StarredMessage.changeset(attrs)
      |> Repo.insert(on_conflict: :nothing)
      |> case do
        {:ok, record} ->
          Endpoint.broadcast("chat:#{chat_id}", "message_starred", %{message_id: message_id, user_id: user_id})
          {:ok, record}

        {:error, changeset} -> {:error, changeset}
      end
    end
  end

  def unstar_message(%Users.User{id: user_id}, chat_id, message_id) do
    with :ok <- ensure_membership(user_id, chat_id) do
      case Repo.one(from sm in StarredMessage, where: sm.message_id == ^message_id and sm.user_id == ^user_id and sm.chat_id == ^chat_id) do
        nil -> :ok
        star ->
          Repo.delete(star)
          Endpoint.broadcast("chat:#{star.chat_id}", "message_unstarred", %{message_id: message_id, user_id: user_id})
          :ok
      end
    end
  end

  def list_starred(%Users.User{id: user_id}) do
    Repo.all(from sm in StarredMessage, where: sm.user_id == ^user_id)
  end

  def pin_chat(%Users.User{id: user_id}, chat_id, position \\ 0) do
    with :ok <- ensure_membership(user_id, chat_id) do
      attrs = %{user_id: user_id, chat_id: chat_id, position: position}

      %PinnedChat{}
      |> PinnedChat.changeset(attrs)
      |> Repo.insert(on_conflict: {:replace, [:position]}, conflict_target: [:user_id, :chat_id])
      |> case do
        {:ok, record} ->
          Endpoint.broadcast("user:#{user_id}", "chat_pinned", %{chat_id: chat_id, position: position})
          {:ok, record}

        {:error, changeset} -> {:error, changeset}
      end
    end
  end

  def unpin_chat(%Users.User{id: user_id}, chat_id) do
    Repo.delete_all(from pc in PinnedChat, where: pc.user_id == ^user_id and pc.chat_id == ^chat_id)
    Endpoint.broadcast("user:#{user_id}", "chat_unpinned", %{chat_id: chat_id})
    :ok
  end

  def list_pins(%Users.User{id: user_id}) do
    Repo.all(from pc in PinnedChat, where: pc.user_id == ^user_id, order_by: [asc: pc.position, asc: pc.inserted_at])
  end

  def search_messages(%Users.User{} = user, query, opts \\ []) when is_binary(query) do
    limit = Keyword.get(opts, :limit, 50)
    q = "%#{query}%"

    message_query =
      from mi in MessageIndex,
        where: ilike(mi.content_preview, ^q),
        order_by: [desc: mi.sent_at],
        limit: ^limit

    message_query
    |> Repo.all()
    |> Enum.filter(&user_in_chat?(user, &1.chat_id))
  end

  def delete_message(chat_id, message_id) do
    conn = Cluster.connection()
    table = if String.starts_with?(chat_id, "group:"), do: @group_table, else: @message_table
    column = if table == @group_table, do: "group_id", else: "chat_id"

    query = Xandra.prepare!(conn, "DELETE FROM #{table} WHERE #{column} = ? AND message_id = ?")
    exec(conn, query, [chat_id, message_id])

    Repo.delete_all(from mi in MessageIndex, where: mi.message_id == ^message_id)
    Endpoint.broadcast("chat:#{chat_id}", "message_deleted", %{message_id: message_id})
    :ok
  end

  def manage_group(%Users.User{} = admin, %{"action" => "create"} = params) do
    Users.create_group(admin, params)
  end

  def manage_group(_admin, _params), do: {:error, :unsupported_action}

  def typing(chat_id, %Users.User{id: user_id}) do
    Presence.typing(chat_id, user_id)
    Endpoint.broadcast("chat:#{chat_id}", "typing", %{user_id: user_id})
  end

  def chat_identifier(%{"chat_id" => chat_id}) when is_binary(chat_id), do: chat_id

  def chat_identifier(%{"recipient_id" => recipient_id, "scope" => "direct", "sender_id" => sender_id}) do
    [sender_id, recipient_id]
    |> Enum.sort()
    |> Enum.join(":")
  end

  def chat_identifier(%{"group_id" => group_id}), do: "group:" <> group_id

  def message_status(_chat_id, message_id) do
    Repo.get(MessageIndex, message_id)
    |> case do
      nil -> :unknown
      %MessageIndex{status: status} -> status
    end
  end

  defp broadcast_message(chat_id, payload, params) do
    Endpoint.broadcast("chat:#{chat_id}", "new_message", Map.merge(payload, %{meta: params}))
  end

  defp persist_to_cassandra(%{scope: :direct} = payload, params) do
    conn = Cluster.connection()
    encrypted_content = encrypted_content(payload[:content], payload[:chat_id])

    query =
      Xandra.prepare!(conn, "INSERT INTO #{@message_table} (chat_id, message_id, sender_id, content, type, timestamp, status) VALUES (?, ?, ?, ?, ?, ?, ?)")

    values = [payload.chat_id, payload.message_id, payload.sender_id, encrypted_content, Atom.to_string(payload.type), payload.timestamp, "sent"]
    :ok = exec(conn, query, values)

    maybe_track_delivery(payload.chat_id, payload.message_id, params)
  end

  defp persist_to_cassandra(%{scope: :group} = payload, params) do
    conn = Cluster.connection()
    encrypted_content = encrypted_content(payload[:content], payload[:chat_id])

    query =
      Xandra.prepare!(conn, "INSERT INTO #{@group_table} (group_id, message_id, sender_id, content, type, timestamp, status) VALUES (?, ?, ?, ?, ?, ?, ?)")

    values = [payload.chat_id, payload.message_id, payload.sender_id, encrypted_content, Atom.to_string(payload.type), payload.timestamp, "sent"]
    :ok = exec(conn, query, values)

    maybe_track_delivery(payload.chat_id, payload.message_id, params)
  end

  defp persist_to_index(payload) do
    preview = preview_content(payload.content)

    params = %{
      message_id: payload.message_id,
      chat_id: payload.chat_id,
      sender_id: payload.sender_id,
      content_preview: preview,
      message_type: payload.type,
      sent_at: payload.timestamp
    }

    %MessageIndex{}
    |> MessageIndex.changeset(params)
    |> Repo.insert(on_conflict: {:replace, [:content_preview, :sent_at]}, conflict_target: :message_id)
  end

  defp build_payload(chat_id, message_id, sender_id, content, type, timestamp, scope) do
    %{
      chat_id: chat_id,
      message_id: message_id,
      sender_id: sender_id,
      content: content,
      type: type,
      timestamp: timestamp,
      scope: scope
    }
  end

  defp table_for_chat("group:" <> _), do: {@group_table, "group_id"}
  defp table_for_chat(_), do: {@message_table, "chat_id"}

  defp exec(conn, query, params) do
    case Xandra.execute(conn, query, params) do
      {:ok, _} -> :ok
      {:error, reason} -> raise "Cassandra write failed: #{inspect(reason)}"
    end
  end

  defp encrypted_content(content, chat_id) do
    key = KeyManager.key_for_chat(chat_id)
    Encryption.encrypt(Jason.encode!(content), key)
  end

  defp decrypt_content(ciphertext, chat_id) do
    key = KeyManager.key_for_chat(chat_id)
    ciphertext
    |> Encryption.decrypt(key)
    |> Jason.decode!()
  end

  defp message_scope(params, chat_id) do
    cond do
      Map.get(params, "scope") in ["group", :group] -> :group
      String.starts_with?(chat_id, "group:") -> :group
      true -> :direct
    end
  end

  defp preview_content(content) when is_binary(content), do: String.slice(content, 0, 120)
  defp preview_content(%{"text" => text}), do: preview_content(text)
  defp preview_content(%{text: text}), do: preview_content(text)
  defp preview_content(_), do: ""

  @valid_types [:text, :image, :video, :audio, :document]

  @reaction_values [:heart, :laugh, :thumbs_up, :fire, :wow, :cry]

  defp parse_message_type(nil), do: :text
  defp parse_message_type(type) when is_atom(type) and type in @valid_types, do: type
  defp parse_message_type(type) when is_binary(type) do
    type_atom = String.to_existing_atom(type)
    if type_atom in @valid_types, do: type_atom, else: :text
  rescue
    ArgumentError -> :text
  end

  defp parse_message_type(_), do: :text

  defp parse_reaction(nil), do: :heart
  defp parse_reaction(reaction) when is_atom(reaction) and reaction in @reaction_values, do: reaction
  defp parse_reaction(reaction) when is_binary(reaction) do
    case reaction |> String.downcase() |> String.replace("-", "_") do
      "heart" -> :heart
      "laugh" -> :laugh
      "thumbs_up" -> :thumbs_up
      "fire" -> :fire
      "wow" -> :wow
      "cry" -> :cry
      _ -> :heart
    end
  end

  defp parse_reaction(_), do: :heart

  defp status_from_string(nil), do: :sent
  defp status_from_string(status) when is_atom(status) and status in [:sent, :delivered, :seen], do: status
  defp status_from_string(status) when is_binary(status) do
    case status do
      "sent" -> :sent
      "delivered" -> :delivered
      "seen" -> :seen
      _ -> :sent
    end
  end

  defp decode_payload(row, chat_id) do
    %{
      "message_id" => message_id,
      "sender_id" => sender_id,
      "content" => content,
      "type" => type,
      "timestamp" => timestamp,
      "status" => status
    } = row

    %{
      chat_id: chat_id,
      message_id: message_id,
      sender_id: sender_id,
      content: decrypt_content(content, chat_id),
      type: parse_message_type(type),
      timestamp: timestamp,
      status: status_from_string(status)
    }
  end

  defp maybe_track_delivery(chat_id, message_id, params) do
    Endpoint.broadcast("chat:#{chat_id}", "message_sent", %{message_id: message_id, status: "sent", meta: params})
  end

  defp user_in_chat?(%Users.User{id: user_id}, "group:" <> group_id) do
    Users.group_member?(user_id, group_id)
  end

  defp user_in_chat?(%Users.User{id: user_id}, chat_id) do
    String.contains?(chat_id, user_id)
  end

  defp ensure_membership(user_id, "group:" <> group_id) do
    if Users.group_member?(user_id, group_id), do: :ok, else: {:error, :forbidden}
  end

  defp ensure_membership(user_id, chat_id) do
    if String.contains?(chat_id, user_id), do: :ok, else: {:error, :forbidden}
  end
end
