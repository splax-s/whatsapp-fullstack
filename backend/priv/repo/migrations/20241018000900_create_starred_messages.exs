defmodule WhatsappBackend.Repo.Migrations.CreateStarredMessages do
  use Ecto.Migration

  def change do
    create table(:starred_messages, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :message_id, :binary_id, null: false
      add :chat_id, :string, null: false
      add :user_id, :binary_id, null: false

      timestamps(updated_at: false)
    end

    create unique_index(:starred_messages, [:user_id, :message_id])
  end
end
