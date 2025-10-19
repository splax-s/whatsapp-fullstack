defmodule WhatsappBackend.Auth do
  @moduledoc "Authentication with JWT and session management."

  alias WhatsappBackend.{Repo, Users}
  alias WhatsappBackend.Users.{User, Session}
  alias WhatsappBackend.Guardian

  import Ecto.Query

  @jwt_ttl {1, :hour}
  @refresh_ttl {7, :day}

  def authenticate_user(%{"email" => email, "password" => password} = attrs) do
    with %User{} = user <- Users.get_user_by_email(email),
         true <- Argon2.verify_pass(password, user.password_hash) do
      issue_tokens(user, attrs)
    else
      _ -> {:error, :invalid_credentials}
    end
  end

  def refresh_session(refresh_token) do
    with {:ok, %{"sub" => user_id}} <- Guardian.decode_and_verify(refresh_token, %{"typ" => "refresh"}),
         %User{} = user <- Users.get_user(user_id),
         true <- session_active?(user_id, refresh_token) do
      issue_tokens(user, %{"device_info" => %{"origin" => "refresh"}})
    else
      _ -> {:error, :invalid_token}
    end
  end

  def revoke_session(refresh_token) do
    Repo.get_by(Session, token: refresh_token)
    |> case do
      nil -> {:error, :not_found}
      session -> Repo.delete(session)
    end
  end

  defp issue_tokens(user, attrs) do
    {:ok, access_token, _claims} = Guardian.encode_and_sign(user, %{}, ttl: @jwt_ttl)
    {:ok, refresh_token, _} = Guardian.encode_and_sign(user, %{"typ" => "refresh"}, ttl: @refresh_ttl, token_type: "refresh")

    device_info = Map.get(attrs, "device_info", %{})

  ttl_seconds = ttl_seconds(@refresh_ttl)

    case %Session{}
         |> Session.changeset(%{
           user_id: user.id,
           token: refresh_token,
           device_info: device_info,
           expires_at: DateTime.add(DateTime.utc_now(), ttl_seconds, :second)
         })
         |> Repo.insert(on_conflict: :replace_all, conflict_target: :token) do
      {:ok, _session} ->
        {:ok,
         %{
           access_token: access_token,
           refresh_token: refresh_token,
           user: user,
           expires_in: ttl_seconds(@jwt_ttl)
         }}

      {:error, _changeset} ->
        {:error, :session_persist_failed}
    end
  end

  defp session_active?(user_id, refresh_token) do
    Repo.one(from s in Session, where: s.user_id == ^user_id and s.token == ^refresh_token) != nil
  end

  defp ttl_seconds({amount, unit}) when is_integer(amount) do
    multiplier =
      case unit do
        :second -> 1
        :seconds -> 1
        :minute -> 60
        :minutes -> 60
        :hour -> 3600
        :hours -> 3600
        :day -> 86_400
        :days -> 86_400
        _ -> 1
      end

    amount * multiplier
  end

  defp ttl_seconds(value) when is_integer(value), do: value
end
