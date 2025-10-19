defmodule WhatsappBackend.Users.Group do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "groups" do
    field :name, :string
    field :photo, :string
    belongs_to :admin, WhatsappBackend.Users.User

    many_to_many :members, WhatsappBackend.Users.User, join_through: "group_members"

    timestamps()
  end

  def changeset(group, attrs) do
    group
    |> cast(attrs, [:name, :photo, :admin_id])
    |> validate_required([:name, :admin_id])
  end
end
