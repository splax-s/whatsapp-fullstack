defmodule WhatsappBackend.Users.GroupMember do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key false
  @foreign_key_type :binary_id

  schema "group_members" do
    belongs_to :user, WhatsappBackend.Users.User
    belongs_to :group, WhatsappBackend.Users.Group
    field :joined_at, :utc_datetime_usec

    timestamps(updated_at: false)
  end

  def changeset(member, attrs) do
    member
    |> cast(attrs, [:user_id, :group_id, :joined_at])
    |> validate_required([:user_id, :group_id])
    |> unique_constraint(:user_id, name: :group_members_user_id_group_id_index)
  end
end
