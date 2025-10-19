defmodule WhatsappBackend.Repo.Migrations.CreateMessageReactions do
  use Ecto.Migration

  def change do
    create table(:message_reactions, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :message_id, :binary_id, null: false
      add :chat_id, :string, null: false
      add :user_id, :binary_id, null: false
      add :reaction, :string, null: false

      timestamps(updated_at: false)
    end

    create unique_index(:message_reactions, [:message_id, :user_id])
    create index(:message_reactions, [:chat_id])
  end
end
