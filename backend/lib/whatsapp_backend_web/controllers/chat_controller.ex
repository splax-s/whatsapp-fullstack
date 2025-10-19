defmodule WhatsappBackendWeb.ChatController do
  use WhatsappBackendWeb, :controller

  alias WhatsappBackend
  alias Guardian.Plug

  action_fallback WhatsappBackendWeb.FallbackController

  def history(conn, %{"chat_id" => chat_id} = params) do
    limit = params |> Map.get("limit", "50") |> String.to_integer()
    messages = WhatsappBackend.load_chat_history(chat_id, limit: limit)
    render(conn, "messages.json", %{messages: messages})
  end

  def search(conn, %{"q" => query} = params) do
    limit = params |> Map.get("limit", "50") |> String.to_integer()
    user = Plug.current_resource(conn)
    results = WhatsappBackend.search_messages(user, query, limit: limit)
    render(conn, "messages.json", %{messages: results})
  end

  def send(conn, %{"chat_id" => chat_id} = params) do
    user = Plug.current_resource(conn)
    params = Map.put(params, "chat_id", chat_id)

    with {:ok, payload} <- WhatsappBackend.send_message(user, params) do
      render(conn, "message.json", payload)
    end
  end

  def starred(conn, _params) do
    user = Plug.current_resource(conn)
    starred = WhatsappBackend.list_starred(user)
    render(conn, "starred.json", %{starred: starred})
  end

  def pins(conn, _params) do
    user = Plug.current_resource(conn)
    pins = WhatsappBackend.list_pins(user)
    render(conn, "pins.json", %{pins: pins})
  end

  def mark_read(conn, %{"chat_id" => chat_id, "message_ids" => ids}) do
    user = Plug.current_resource(conn)
    WhatsappBackend.mark_read(user, chat_id, ids)
    send_resp(conn, :no_content, "")
  end

  def react(conn, %{"chat_id" => chat_id, "message_id" => message_id} = params) do
    user = Plug.current_resource(conn)

    with {:ok, _record} <- WhatsappBackend.react_to_message(user, chat_id, message_id, Map.get(params, "reaction")) do
      send_resp(conn, :created, "")
    end
  end

  def remove_reaction(conn, %{"chat_id" => chat_id, "message_id" => message_id}) do
    user = Plug.current_resource(conn)
    :ok = WhatsappBackend.remove_reaction(user, chat_id, message_id)
    send_resp(conn, :no_content, "")
  end

  def reactions(conn, %{"chat_id" => _chat_id, "message_id" => message_id}) do
    reactions = WhatsappBackend.list_reactions(message_id)
    render(conn, "reactions.json", %{reactions: reactions})
  end

  def star(conn, %{"chat_id" => chat_id, "message_id" => message_id}) do
    user = Plug.current_resource(conn)

    with {:ok, _} <- WhatsappBackend.star_message(user, chat_id, message_id) do
      send_resp(conn, :created, "")
    end
  end

  def unstar(conn, %{"chat_id" => chat_id, "message_id" => message_id}) do
    user = Plug.current_resource(conn)
    :ok = WhatsappBackend.unstar_message(user, chat_id, message_id)
    send_resp(conn, :no_content, "")
  end

  def pin(conn, %{"chat_id" => chat_id} = params) do
    user = Plug.current_resource(conn)
    position = params |> Map.get("position", "0") |> to_int()

    with {:ok, _} <- WhatsappBackend.pin_chat(user, chat_id, position) do
      send_resp(conn, :created, "")
    end
  end

  def unpin(conn, %{"chat_id" => chat_id}) do
    user = Plug.current_resource(conn)
    :ok = WhatsappBackend.unpin_chat(user, chat_id)
    send_resp(conn, :no_content, "")
  end

  defp to_int(value) when is_integer(value), do: value
  defp to_int(value) when is_binary(value), do: String.to_integer(value)
  defp to_int(_), do: 0
end
