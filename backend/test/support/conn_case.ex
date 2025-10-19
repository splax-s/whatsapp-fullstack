defmodule WhatsappBackendWeb.ConnCase do
  use ExUnit.CaseTemplate

  using do
    quote do
      import Plug.Conn
      import Phoenix.ConnTest
      alias WhatsappBackendWeb.Router.Helpers, as: Routes

      @endpoint WhatsappBackendWeb.Endpoint
    end
  end

  setup tags do
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(WhatsappBackend.Repo)

    unless tags[:async] do
      Ecto.Adapters.SQL.Sandbox.mode(WhatsappBackend.Repo, {:shared, self()})
    end

    {:ok, conn: Phoenix.ConnTest.build_conn()}
  end
end
