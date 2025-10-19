defmodule WhatsappBackend.Telemetry do
  @moduledoc """
  Basic telemetry supervisor wiring metrics to Phoenix dashboard and custom analytics.
  """

  use Supervisor

  def start_link(arg) do
    Supervisor.start_link(__MODULE__, arg, name: __MODULE__)
  end

  @impl true
  def init(_arg) do
    children = [
      :telemetry_poller.child_spec(measurements: [], period: 10_000)
    ]

    Supervisor.init(children, strategy: :one_for_one)
  end
end
