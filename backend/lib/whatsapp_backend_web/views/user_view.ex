defmodule WhatsappBackendWeb.UserView do
  use WhatsappBackendWeb, :view

  def render("user.json", %{user: user}) do
    %{user: serialize_user(user)}
  end

  def render("contacts.json", %{contacts: contacts}) do
    %{contacts: Enum.map(contacts, &serialize_user/1)}
  end

  defp serialize_user(user) do
    %{
      id: user.id,
      email: user.email,
      username: user.username,
      about: user.about,
      language: user.language,
      profile_photo: user.profile_photo,
      last_seen: user.last_seen
    }
  end
end
