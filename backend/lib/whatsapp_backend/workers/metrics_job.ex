defmodule WhatsappBackend.Workers.MetricsJob do
  @moduledoc "Aggregate message analytics from Cassandra into Postgres."

  use Oban.Worker, queue: :analytics

  alias WhatsappBackend.Repo
  alias WhatsappBackend.Users.{User, Group}
  alias WhatsappBackend.Admin.MetricSnapshot
  alias WhatsappBackend.Cassandra.Cluster
  import Ecto.Query

  @message_table "messages_by_chat"

  @impl Oban.Worker
  def perform(%Oban.Job{}) do
    today = Date.utc_today()
    total_messages = count_messages()
    active_users = count_active_users()
  groups = Repo.aggregate(Group, :count, :id)

    snapshot = %{
      date: today,
      total_messages: total_messages,
      active_users: active_users,
      groups: groups
    }

    Repo.insert(
      MetricSnapshot.changeset(%MetricSnapshot{}, snapshot),
      on_conflict: {:replace, [:total_messages, :active_users, :groups]},
      conflict_target: :date
    )

    :ok
  end

  defp count_messages do
    conn = Cluster.connection()
    query = Xandra.prepare!(conn, "SELECT count(*) as total FROM #{@message_table}")

    case Xandra.execute(conn, query, []) do
      {:ok, %Xandra.Page{} = page} ->
        page |> Enum.at(0) |> Map.get("count") || 0

      _ -> 0
    end
  end

  defp count_active_users do
    Repo.aggregate(from(u in User, where: u.is_blocked == false), :count, :id)
  end
end
