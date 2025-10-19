defmodule WhatsappBackend.Repo.Migrations.CreateFlaggedMessages do
  use Ecto.Migration

  def change do
    create table(:flagged_messages, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :message_id, :binary_id, null: false
      add :chat_id, :string, null: false
      add :reason, :text, null: false
      add :status, :string, default: "pending", null: false
      add :reported_by, :binary_id

      timestamps()
    end

    create index(:flagged_messages, [:status])
    create index(:flagged_messages, [:message_id])
  end
end
