defmodule WhatsappBackend.Cassandra.Migrations do
  @moduledoc "Utilities for provisioning Cassandra keyspaces and tables."

  require Logger

  alias Xandra

  @default_replication "{'class': 'SimpleStrategy', 'replication_factor': 1}"

  @doc """
  Ensure the Cassandra keyspace exists and apply all schema statements bundled with the
  application. The replication strategy can be overridden by passing
  `replication: "{'class': 'NetworkTopologyStrategy', ...}` in `opts`.
  """
  def migrate(opts \\ []) do
    config = Application.fetch_env!(:whatsapp_backend, WhatsappBackend.Cassandra)

    nodes = Keyword.fetch!(config, :nodes)
    keyspace = Keyword.fetch!(config, :keyspace)
    replication = Keyword.get(opts, :replication, @default_replication)

    ensure_keyspace(nodes, keyspace, replication)

    {:ok, conn} = Xandra.start_link(nodes: nodes, keyspace: keyspace)

    try do
      statements()
      |> Enum.each(fn statement ->
        Logger.debug("[cassandra] applying #{statement}")
        execute!(conn, statement)
      end)
    after
      Xandra.stop(conn)
    end

    :ok
  end

  defp ensure_keyspace(nodes, keyspace, replication_clause) do
    {:ok, conn} = Xandra.start_link(nodes: nodes)

    statement =
      "CREATE KEYSPACE IF NOT EXISTS #{keyspace} WITH replication = #{replication_clause} AND durable_writes = true"

    try do
      execute!(conn, statement)
    after
      Xandra.stop(conn)
    end
  end

  defp statements do
    :whatsapp_backend
    |> :code.priv_dir()
    |> Path.join("cassandra/schema.cql")
    |> File.read!()
    |> String.split(";", trim: true)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
  end

  defp execute!(conn, statement) do
    case Xandra.execute(conn, statement, []) do
      {:ok, _} -> :ok
      {:error, reason} -> raise "Cassandra statement failed: #{inspect(reason)}"
    end
  end
end
