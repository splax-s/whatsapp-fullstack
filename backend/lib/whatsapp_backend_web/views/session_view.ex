defmodule WhatsappBackendWeb.SessionView do
  use WhatsappBackendWeb, :view

  def render("sessions.json", %{sessions: sessions}) do
    %{sessions: Enum.map(sessions, &serialize_session/1)}
  end

  defp serialize_session(session) do
    %{
      id: session.id,
      user_id: session.user_id,
      device_info: session.device_info,
      token: session.token,
      expires_at: session.expires_at,
      inserted_at: session.inserted_at
    }
  end
end
