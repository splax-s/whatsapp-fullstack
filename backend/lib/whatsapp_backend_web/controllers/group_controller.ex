defmodule WhatsappBackendWeb.GroupController do
  use WhatsappBackendWeb, :controller

  alias WhatsappBackend
  alias WhatsappBackend.Users
  alias Guardian.Plug

  action_fallback WhatsappBackendWeb.FallbackController

  def index(conn, _params) do
    user = Plug.current_resource(conn)
    groups = Users.list_groups(user.id)
    render(conn, "groups.json", %{groups: groups})
  end

  def create(conn, params) do
    admin = Plug.current_resource(conn)

    with {:ok, group} <- WhatsappBackend.manage_group(admin, Map.put(params, "action", "create")) do
      render(conn, "group.json", %{group: group})
    end
  end

  def add_member(conn, %{"id" => group_id, "user_id" => user_id}) do
    with {:ok, _} <- Users.add_group_member(group_id, user_id) do
      send_resp(conn, :created, "")
    end
  end

  def remove_member(conn, %{"id" => group_id, "user_id" => user_id}) do
    Users.remove_group_member(group_id, user_id)
    send_resp(conn, :no_content, "")
  end
end
