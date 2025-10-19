defmodule WhatsappBackend.Repo.Migrations.CreatePinnedChats do
  use Ecto.Migration

  def change do
    create table(:pinned_chats, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, :binary_id, null: false
      add :chat_id, :string, null: false
      add :position, :integer, default: 0

      timestamps(updated_at: false)
    end

    create unique_index(:pinned_chats, [:user_id, :chat_id])
  end
end
