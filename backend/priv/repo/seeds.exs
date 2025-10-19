alias WhatsappBackend.Repo
alias WhatsappBackend.Admin.AdminUser

email = System.get_env("ADMIN_EMAIL") || "ops@signalstack.dev"
password = System.get_env("ADMIN_PASSWORD") || "supersecureops!"
role_input = System.get_env("ADMIN_ROLE") || "super_admin"

role =
  try do
    role_input
    |> String.to_existing_atom()
    |> case do
      atom when atom in [:super_admin, :moderator] -> atom
      atom ->
        Mix.shell().error("Unsupported ADMIN_ROLE #{inspect(atom)}, defaulting to :super_admin")
        :super_admin
    end
  rescue
    ArgumentError ->
      Mix.shell().error("Unknown ADMIN_ROLE '#{role_input}', defaulting to :super_admin")
      :super_admin
  end

attrs = %{"email" => email, "password" => password, "role" => role}

case Repo.get_by(AdminUser, email: email) do
  nil ->
    %AdminUser{}
    |> AdminUser.changeset(attrs)
    |> Repo.insert!()
    |> then(fn admin ->
      Mix.shell().info("Seeded admin user #{admin.email}")
      admin
    end)

  admin ->
    admin
    |> AdminUser.changeset(attrs)
    |> Repo.update!()
    |> then(fn _ -> Mix.shell().info("Updated admin user #{email}") end)
end
