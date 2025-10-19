defmodule WhatsappBackend.Chat.StarredMessage do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "starred_messages" do
    field :message_id, :binary_id
    field :chat_id, :string
    field :user_id, :binary_id

    timestamps(updated_at: false)
  end

  def changeset(star, attrs) do
    star
    |> cast(attrs, [:message_id, :chat_id, :user_id])
    |> validate_required([:message_id, :chat_id, :user_id])
    |> unique_constraint([:user_id, :message_id])
  end
end
