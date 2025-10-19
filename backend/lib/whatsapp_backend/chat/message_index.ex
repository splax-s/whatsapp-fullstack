defmodule WhatsappBackend.Chat.MessageIndex do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:message_id, :binary_id, autogenerate: false}
  @foreign_key_type :binary_id

  schema "message_index" do
  field :chat_id, :string
    field :sender_id, :binary_id
    field :content_preview, :string
    field :message_type, Ecto.Enum, values: [:text, :image, :video, :audio, :document]
    field :sent_at, :utc_datetime_usec
    field :reactions, :map, default: %{}
    field :status, Ecto.Enum, values: [:sent, :delivered, :seen], default: :sent

    timestamps(updated_at: false)
  end

  def changeset(index, attrs) do
    index
    |> cast(attrs, [:message_id, :chat_id, :sender_id, :content_preview, :message_type, :sent_at, :reactions, :status])
    |> validate_required([:message_id, :chat_id, :sender_id, :content_preview, :message_type, :sent_at])
  end
end
