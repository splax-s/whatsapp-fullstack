defmodule WhatsappBackendWeb.GroupView do
  use WhatsappBackendWeb, :view

  alias WhatsappBackendWeb.UserView

  def render("groups.json", %{groups: groups}) do
    %{groups: Enum.map(groups, &render("group.json", %{group: &1}))}
  end

  def render("group.json", %{group: group}) do
    %{
      id: group.id,
      name: group.name,
      photo: group.photo,
      admin_id: group.admin_id,
      members: Enum.map(group.members || [], fn member ->
        UserView.render("user.json", %{user: member})
      end)
    }
  end
end
