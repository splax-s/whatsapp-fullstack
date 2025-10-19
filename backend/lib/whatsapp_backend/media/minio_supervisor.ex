defmodule WhatsappBackend.Media.MinioSupervisor do
  @moduledoc false
  use Supervisor

  def start_link(opts) do
    Supervisor.start_link(__MODULE__, opts, name: __MODULE__)
  end

  @impl true
  def init(_opts) do
    children = [
      {Task.Supervisor, name: WhatsappBackend.Media.UploadSupervisor}
    ]

    Supervisor.init(children, strategy: :one_for_one)
  end
end
