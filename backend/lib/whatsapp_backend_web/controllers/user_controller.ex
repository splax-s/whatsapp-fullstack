defmodule WhatsappBackendWeb.UserController do
  use WhatsappBackendWeb, :controller

  alias WhatsappBackend.Users
  alias WhatsappBackend
  alias Guardian.Plug

  action_fallback WhatsappBackendWeb.FallbackController

  def me(conn, _params) do
    user = Plug.current_resource(conn)
    render(conn, "user.json", %{user: user})
  end

  def update_profile(conn, params) do
    user = Plug.current_resource(conn)

    with {:ok, updated} <- WhatsappBackend.update_profile(user, params) do
      render(conn, "user.json", %{user: updated})
    end
  end

  def contacts(conn, _params) do
    user = Plug.current_resource(conn)
    contacts = WhatsappBackend.list_contacts(user)
    render(conn, "contacts.json", %{contacts: contacts})
  end

  def block(conn, %{"user_id" => user_id}) do
    current = Plug.current_resource(conn)

    with %Users.User{} = target <- Users.get_user(user_id),
         {:ok, _target} <- WhatsappBackend.block_user(current, target) do
      send_resp(conn, :no_content, "")
    else
      nil -> {:error, :not_found}
    end
  end

  def unblock(conn, %{"user_id" => user_id}) do
    with %Users.User{} = target <- Users.get_user(user_id),
         {:ok, _} <- WhatsappBackend.unblock_user(target) do
      send_resp(conn, :no_content, "")
    else
      nil -> {:error, :not_found}
    end
  end
end
