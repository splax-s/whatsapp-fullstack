defmodule WhatsappBackend.Users.PrivacySettings do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key false

  embedded_schema do
    field :last_seen_visibility, Ecto.Enum, values: [:everyone, :contacts, :nobody], default: :everyone
    field :profile_photo_visibility, Ecto.Enum, values: [:everyone, :contacts, :nobody], default: :everyone
    field :read_receipts, :boolean, default: true
  end

  def changeset(struct, attrs) do
    struct
    |> cast(attrs, [:last_seen_visibility, :profile_photo_visibility, :read_receipts])
    |> validate_required([:last_seen_visibility, :profile_photo_visibility, :read_receipts])
  end
end
