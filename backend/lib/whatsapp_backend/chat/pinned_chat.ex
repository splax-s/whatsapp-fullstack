defmodule WhatsappBackend.Chat.PinnedChat do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}

  schema "pinned_chats" do
    field :user_id, :binary_id
    field :chat_id, :string
    field :position, :integer, default: 0

    timestamps(updated_at: false)
  end

  def changeset(pin, attrs) do
    pin
    |> cast(attrs, [:user_id, :chat_id, :position])
    |> validate_required([:user_id, :chat_id])
    |> unique_constraint([:user_id, :chat_id])
  end
end
