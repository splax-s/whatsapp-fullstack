defmodule WhatsappBackendWeb.PresenceController do
  use WhatsappBackendWeb, :controller

  alias WhatsappBackend

  def online(conn, _params) do
    json(conn, %{online: WhatsappBackend.online_users()})
  end
end
