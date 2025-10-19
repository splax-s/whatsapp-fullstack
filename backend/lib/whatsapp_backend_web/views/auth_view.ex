defmodule WhatsappBackendWeb.AuthView do
  use WhatsappBackendWeb, :view

  def render("auth.json", %{access_token: access_token, refresh_token: refresh, user: user, expires_in: ttl}) do
    %{
      access_token: access_token,
      refresh_token: refresh,
      expires_in: ttl,
      user: %{
        id: user.id,
        email: user.email,
        username: user.username,
        about: user.about,
        language: user.language,
        last_seen: user.last_seen
      }
    }
  end
end
