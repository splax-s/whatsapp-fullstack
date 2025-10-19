defmodule WhatsappBackend.Repo.Migrations.CreateMessageIndex do
  use Ecto.Migration

  def change do
    create table(:message_index, primary_key: false) do
      add :message_id, :binary_id, primary_key: true
      add :chat_id, :string, null: false
      add :sender_id, :binary_id, null: false
      add :content_preview, :text, null: false
      add :message_type, :string, null: false
      add :sent_at, :utc_datetime_usec, null: false
      add :reactions, :map
      add :status, :string, null: false, default: "sent"

      timestamps(updated_at: false)
    end

    create index(:message_index, [:chat_id])
    create index(:message_index, [:sender_id])
    create index(:message_index, [:status])
  end
end
