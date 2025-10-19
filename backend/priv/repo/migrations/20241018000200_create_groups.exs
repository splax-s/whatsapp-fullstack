defmodule WhatsappBackend.Repo.Migrations.CreateGroups do
  use Ecto.Migration

  def change do
    create table(:groups, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :name, :string, null: false
      add :photo, :string
      add :admin_id, references(:users, type: :binary_id, on_delete: :nothing), null: false

      timestamps()
    end

    create table(:group_members, primary_key: false) do
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      add :group_id, references(:groups, type: :binary_id, on_delete: :delete_all), null: false
      add :joined_at, :utc_datetime_usec

      timestamps(updated_at: false)
    end

    create unique_index(:group_members, [:user_id, :group_id], name: :group_members_user_id_group_id_index)
  end
end
