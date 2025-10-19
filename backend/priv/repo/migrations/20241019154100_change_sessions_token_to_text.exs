defmodule WhatsappBackend.Repo.Migrations.ChangeSessionsTokenToText do
  use Ecto.Migration

  def up do
    alter table(:sessions) do
      modify :token, :text, null: false
    end
  end

  def down do
    alter table(:sessions) do
      modify :token, :string, null: false
    end
  end
end
