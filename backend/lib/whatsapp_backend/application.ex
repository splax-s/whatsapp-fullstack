defmodule WhatsappBackend.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      WhatsappBackend.Telemetry,
      WhatsappBackend.Repo,
      {Phoenix.PubSub, name: WhatsappBackend.PubSub},
      WhatsappBackend.Redis.Supervisor,
      WhatsappBackend.Cassandra.Cluster,
      WhatsappBackend.Media.MinioSupervisor,
      {Oban, Application.fetch_env!(:whatsapp_backend, WhatsappBackend.Oban)},
      WhatsappBackend.Workers.AnalyticsSupervisor,
      WhatsappBackendWeb.Endpoint,
      {Finch, name: WhatsappBackend.Finch}
    ]

    opts = [strategy: :one_for_one, name: WhatsappBackend.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    WhatsappBackendWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
