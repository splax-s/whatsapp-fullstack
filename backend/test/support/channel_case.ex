defmodule WhatsappBackendWeb.ChannelCase do
  use ExUnit.CaseTemplate

  using do
    quote do
      use Phoenix.ChannelTest

      @endpoint WhatsappBackendWeb.Endpoint
    end
  end

  setup _tags do
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(WhatsappBackend.Repo)
    :ok
  end
end
