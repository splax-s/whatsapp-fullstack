defmodule WhatsappBackendWeb.AuthControllerTest do
  use WhatsappBackendWeb.ConnCase, async: true

  alias WhatsappBackend.Users

  describe "POST /api/auth/register" do
    test "creates a user and returns auth tokens", %{conn: conn} do
      params = %{
        "username" => "alice",
        "email" => "alice@example.com",
        "password" => "strongpass123"
      }

      conn =
        conn
        |> put_req_header("accept", "application/json")
        |> post(Routes.auth_path(conn, :register), params)

      assert %{
               "access_token" => access_token,
               "refresh_token" => refresh_token,
               "expires_in" => ttl,
               "user" => response_user
             } = json_response(conn, 200)

      refute access_token == ""
      refute refresh_token == ""
      assert is_integer(ttl)
      assert response_user["email"] == params["email"]
      assert response_user["username"] == params["username"]

      assert %Users.User{} = Users.get_user_by_email(params["email"])
    end
  end

  describe "POST /api/auth/login" do
    setup do
      unique = System.unique_integer([:positive])
      email = "user#{unique}@example.com"
      password = "secret-#{unique}"

      {:ok, _user} =
        Users.register_user(%{
          "username" => "user#{unique}",
          "email" => email,
          "password" => password
        })

      {:ok, email: email, password: password}
    end

    test "returns tokens when credentials are valid", %{conn: conn, email: email, password: password} do
      conn =
        conn
        |> put_req_header("accept", "application/json")
        |> post(Routes.auth_path(conn, :login), %{ "email" => email, "password" => password })

      assert %{"access_token" => _, "refresh_token" => _, "user" => user} = json_response(conn, 200)
      assert user["email"] == email
    end

    test "responds with error on invalid credentials", %{conn: conn} do
      conn =
        conn
        |> put_req_header("accept", "application/json")
        |> post(Routes.auth_path(conn, :login), %{ "email" => "nobody@example.com", "password" => "oops" })

      assert %{"error" => "unauthorized"} = json_response(conn, 401)
    end
  end
end
