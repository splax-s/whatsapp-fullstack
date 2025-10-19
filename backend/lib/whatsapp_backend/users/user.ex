defmodule WhatsappBackend.Users.User do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "users" do
    field :username, :string
    field :email, :string
    field :password, :string, virtual: true
    field :password_hash, :string
    field :about, :string
    field :language, :string, default: "en"
    field :last_seen, :utc_datetime_usec
    field :profile_photo, :string
    field :is_blocked, :boolean, default: false

    embeds_one :privacy, WhatsappBackend.Users.PrivacySettings, on_replace: :update

    timestamps()
  end

  def creation_changeset(user, attrs) do
    user
    |> cast(attrs, [:username, :email, :about, :language, :password, :profile_photo])
    |> validate_required([:username, :email, :password])
    |> validate_format(:email, ~r/@/)
    |> unique_constraint(:email)
    |> unique_constraint(:username)
    |> put_password_hash()
    |> put_change(:last_seen, DateTime.utc_now())
    |> cast_embed(:privacy, with: &WhatsappBackend.Users.PrivacySettings.changeset/2, required: false)
  end

  def update_changeset(user, attrs) do
    user
    |> cast(attrs, [:about, :language, :profile_photo, :last_seen])
    |> cast_embed(:privacy, with: &WhatsappBackend.Users.PrivacySettings.changeset/2, required: false)
  end

  defp put_password_hash(changeset) do
    if password = get_change(changeset, :password) do
      hash = Argon2.hash_pwd_salt(password)
      change(changeset, password_hash: hash)
    else
      changeset
    end
  end
end
