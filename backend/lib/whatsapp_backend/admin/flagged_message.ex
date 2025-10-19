defmodule WhatsappBackend.Admin.FlaggedMessage do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "flagged_messages" do
    field :message_id, :binary_id
    field :chat_id, :string
    field :reason, :string
    field :status, Ecto.Enum, values: [:pending, :reviewed, :removed], default: :pending
    field :reported_by, :binary_id

    timestamps()
  end

  def changeset(flag, attrs) do
    flag
    |> cast(attrs, [:message_id, :chat_id, :reason, :status, :reported_by])
    |> validate_required([:message_id, :chat_id, :reason])
  end
end
