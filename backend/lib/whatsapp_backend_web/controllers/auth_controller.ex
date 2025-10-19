defmodule WhatsappBackendWeb.AuthController do
  use WhatsappBackendWeb, :controller

  alias WhatsappBackend

  action_fallback WhatsappBackendWeb.FallbackController

  def register(conn, params) do
    with {:ok, user} <- WhatsappBackend.register_user(params),
         {:ok, tokens} <- WhatsappBackend.authenticate_user(%{"email" => user.email, "password" => params["password"]}) do
      render(conn, "auth.json", tokens)
    end
  end

  def login(conn, params) do
    with {:ok, tokens} <- WhatsappBackend.authenticate_user(params) do
      render(conn, "auth.json", tokens)
    end
  end

  def refresh(conn, %{"refresh_token" => token}) do
    with {:ok, tokens} <- WhatsappBackend.refresh_session(token) do
      render(conn, "auth.json", tokens)
    end
  end
end
