defmodule WhatsappBackendWeb.SessionController do
  use WhatsappBackendWeb, :controller

  alias WhatsappBackend
  alias Guardian.Plug

  action_fallback WhatsappBackendWeb.FallbackController

  def index(conn, _params) do
    user = Plug.current_resource(conn)
    sessions = WhatsappBackend.list_sessions(user)
    render(conn, "sessions.json", %{sessions: sessions})
  end

  def delete(conn, %{"id" => session_id}) do
    user = Plug.current_resource(conn)
    :ok = WhatsappBackend.revoke_session(user, session_id)
    send_resp(conn, :no_content, "")
  end

  def delete_all(conn, _params) do
    user = Plug.current_resource(conn)
    :ok = WhatsappBackend.revoke_all_sessions(user)
    send_resp(conn, :no_content, "")
  end
end
