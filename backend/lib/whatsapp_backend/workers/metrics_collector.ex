defmodule WhatsappBackend.Workers.MetricsCollector do
  @moduledoc "Periodically enqueue analytics aggregation jobs."

  use GenServer
  alias WhatsappBackend.Workers.MetricsJob

  @interval :timer.minutes(5)

  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  @impl true
  def init(_opts) do
    schedule()
    {:ok, %{}}
  end

  @impl true
  def handle_info(:collect, state) do
    %{worker: MetricsJob, queue: :analytics, scheduled_at: DateTime.utc_now()}
    |> MetricsJob.new()
    |> Oban.insert()

    schedule()
    {:noreply, state}
  end

  defp schedule do
    Process.send_after(self(), :collect, @interval)
  end
end
