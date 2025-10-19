defmodule WhatsappBackend.Repo.Migrations.CreateUsers do
  use Ecto.Migration

  def change do
    create table(:users, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :username, :string, null: false
      add :email, :string, null: false
      add :password_hash, :string, null: false
      add :about, :text
      add :language, :string, default: "en"
      add :last_seen, :utc_datetime_usec
      add :profile_photo, :string
      add :is_blocked, :boolean, default: false
      add :privacy, :map

      timestamps()
    end

    create unique_index(:users, [:email])
    create unique_index(:users, [:username])
  end
end
