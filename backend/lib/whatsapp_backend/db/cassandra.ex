defmodule WhatsappBackend.Cassandra.Cluster do
  @moduledoc "Cassandra connection supervision via Xandra."

  use GenServer

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, [], name: __MODULE__)
  end

  @impl true
  def init(_opts) do
    config = Application.fetch_env!(:whatsapp_backend, WhatsappBackend.Cassandra)
    nodes = Keyword.fetch!(config, :nodes)
    keyspace = Keyword.fetch!(config, :keyspace)

    {:ok, conn} = Xandra.start_link(nodes: nodes, keyspace: keyspace, name: WhatsappBackend.Cassandra.Connection)

    {:ok, %{conn: conn}}
  end

  def connection do
    Process.get(:xandra_conn) || WhatsappBackend.Cassandra.Connection
  end
end
