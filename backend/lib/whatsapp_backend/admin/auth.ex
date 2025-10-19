defmodule WhatsappBackend.Admin.Auth do
  @moduledoc "Admin authentication with role-based access control."

  alias WhatsappBackend.Admin.AdminUser
  alias WhatsappBackend.Repo
  alias WhatsappBackend.Admin.Guardian

  def login(%{"email" => email, "password" => password}) do
    with %AdminUser{} = admin <- Repo.get_by(AdminUser, email: email),
         true <- Argon2.verify_pass(password, admin.password_hash),
         {:ok, token, _} <- Guardian.encode_and_sign(admin, %{role: admin.role}) do
      {:ok, %{token: token, admin: admin}}
    else
      _ -> {:error, :invalid_credentials}
    end
  end
end
