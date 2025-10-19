defmodule WhatsappBackendWeb.UserControllerTest do
  use WhatsappBackendWeb.ConnCase

  alias WhatsappBackend.{Auth, Fixtures, Repo, Users}
  alias Ecto.Changeset

  setup %{conn: conn} do
    {user, password} = Fixtures.user_fixture(%{"about" => "Ready to chat"})

    {:ok, %{access_token: token}} = Auth.authenticate_user(%{"email" => user.email, "password" => password})

    authed_conn =
      conn
      |> put_req_header("accept", "application/json")
      |> put_req_header("authorization", "Bearer #{token}")

    {:ok, conn: authed_conn, user: user, password: password, access_token: token}
  end

  describe "GET /api/users/me" do
    test "returns the authenticated user", %{conn: conn, user: user} do
      conn = get(conn, Routes.user_path(conn, :me))

      assert %{"user" => payload} = json_response(conn, 200)
      assert payload["id"] == user.id
      assert payload["email"] == user.email
      assert payload["about"] == "Ready to chat"
    end
  end

  describe "PUT /api/users/profile" do
    test "updates profile fields", %{conn: conn, user: user} do
      update = %{"about" => "Updated bio", "language" => "es"}

      conn = put(conn, Routes.user_path(conn, :update_profile), update)

      assert %{"user" => payload} = json_response(conn, 200)
      assert payload["about"] == "Updated bio"
      assert payload["language"] == "es"

      assert %Users.User{about: "Updated bio", language: "es"} = Users.get_user!(user.id)
    end
  end

  describe "GET /api/users/contacts" do
    test "lists other non-blocked users", %{conn: conn, user: current_user} do
      {contact, _} = Fixtures.user_fixture(%{"about" => "Reachable"})

  {blocked, _} = Fixtures.user_fixture(%{"about" => "Blocked"})
  blocked
  |> Changeset.change(is_blocked: true)
  |> Repo.update!()

      conn = get(conn, Routes.user_path(conn, :contacts))

      assert %{"contacts" => contacts} = json_response(conn, 200)
      ids = Enum.map(contacts, & &1["id"])

      assert contact.id in ids
      refute current_user.id in ids
      refute blocked.id in ids
    end
  end
end
