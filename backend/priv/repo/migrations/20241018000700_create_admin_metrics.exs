defmodule WhatsappBackend.Repo.Migrations.CreateAdminMetrics do
  use Ecto.Migration

  def change do
    create table(:admin_metrics, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :date, :date, null: false
      add :total_messages, :integer, default: 0
      add :active_users, :integer, default: 0
      add :groups, :integer, default: 0

      timestamps(updated_at: false)
    end

    create unique_index(:admin_metrics, [:date])
  end
end
