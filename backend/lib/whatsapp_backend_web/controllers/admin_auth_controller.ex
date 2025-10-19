defmodule WhatsappBackendWeb.AdminAuthController do
  use WhatsappBackendWeb, :controller

  alias WhatsappBackend.Admin

  action_fallback WhatsappBackendWeb.FallbackController

  def login(conn, params) do
    with {:ok, %{token: token, admin: admin}} <- Admin.login(params) do
      json(conn, %{token: token, admin: %{id: admin.id, email: admin.email, role: admin.role}})
    end
  end
end
