defmodule WhatsappBackend.Chat.MessageReaction do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "message_reactions" do
    field :message_id, :binary_id
    field :chat_id, :string
    field :user_id, :binary_id
    field :reaction, Ecto.Enum, values: [:heart, :laugh, :thumbs_up, :fire, :wow, :cry]

    timestamps(updated_at: false)
  end

  def changeset(reaction, attrs) do
    reaction
    |> cast(attrs, [:message_id, :chat_id, :user_id, :reaction])
    |> validate_required([:message_id, :chat_id, :user_id, :reaction])
    |> unique_constraint([:message_id, :user_id])
  end
end
