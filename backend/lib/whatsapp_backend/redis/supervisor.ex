defmodule WhatsappBackend.Redis.Supervisor do
  @moduledoc false
  use Supervisor

  def start_link(_opts) do
    Supervisor.start_link(__MODULE__, [], name: __MODULE__)
  end

  @impl true
  def init(_opts) do
    config = Application.fetch_env!(:whatsapp_backend, WhatsappBackend.Redis)
    url = Keyword.fetch!(config, :url)

    children = [
      {Redix, {url, [name: WhatsappBackend.Redis.Connection]}}
    ]

    Supervisor.init(children, strategy: :one_for_one)
  end
end
