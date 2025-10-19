defmodule WhatsappBackend.Users do
  @moduledoc "User account management, privacy, and presence coordination."

  import Ecto.Query
  alias WhatsappBackend.Repo
  alias WhatsappBackend.Users.{User, Group, GroupMember, Session}
  alias WhatsappBackend.Redis.Presence

  def get_user(id), do: Repo.get(User, id)

  def get_user!(id), do: Repo.get!(User, id)

  def get_user_by_email(email), do: Repo.get_by(User, email: email)

  def register_user(attrs) do
    %User{}
    |> User.creation_changeset(attrs)
    |> Repo.insert()
  end

  def update_profile(%User{} = user, attrs) do
    user
    |> User.update_changeset(attrs)
    |> Repo.update()
  end

  def update_last_seen(%User{} = user) do
    user
    |> User.update_changeset(%{last_seen: DateTime.utc_now()})
    |> Repo.update()
    Presence.online(user.id)
  end

  def list_contacts(%User{} = user) do
    query =
      from u in User,
        where: u.id != ^user.id and u.is_blocked == false,
        select:
          struct(u, [:id, :email, :username, :about, :language, :profile_photo, :last_seen])

    Repo.all(query)
  end

  def block_user(%User{} = _user, %User{} = target) do
    Repo.transaction(fn ->
      Repo.update!(Ecto.Changeset.change(target, is_blocked: true))
      Presence.offline(target.id)
      {:ok, target}
    end)
  end

  def unblock_user(%User{} = target) do
    target
    |> Ecto.Changeset.change(is_blocked: false)
    |> Repo.update()
  end

  def ban_user(user_id) do
    user_id
    |> get_user()
    |> case do
      nil -> {:error, :not_found}
      user ->
        user
        |> Ecto.Changeset.change(is_blocked: true)
        |> Repo.update()
    end
  end

  def unban_user(user_id) do
    user_id
    |> get_user()
    |> case do
      nil -> {:error, :not_found}
      user ->
        user
        |> Ecto.Changeset.change(is_blocked: false)
        |> Repo.update()
    end
  end

  def create_group(%User{} = admin, attrs) do
    members = Map.get(attrs, "member_ids", [])

    Repo.transaction(fn ->
      {:ok, group} =
        %Group{}
        |> Group.changeset(Map.merge(attrs, %{"admin_id" => admin.id}))
        |> Repo.insert()

      Enum.each(members, fn member_id ->
        %GroupMember{}
        |> GroupMember.changeset(%{group_id: group.id, user_id: member_id, joined_at: DateTime.utc_now()})
        |> Repo.insert!()
      end)

      Repo.preload(group, :members)
    end)
  end

  def add_group_member(group_id, user_id) do
    %GroupMember{}
    |> GroupMember.changeset(%{group_id: group_id, user_id: user_id, joined_at: DateTime.utc_now()})
    |> Repo.insert(on_conflict: :nothing)
  end

  def remove_group_member(group_id, user_id) do
    Repo.delete_all(from gm in GroupMember, where: gm.group_id == ^group_id and gm.user_id == ^user_id)
    :ok
  end

  def list_groups(user_id) do
    query =
      from g in Group,
        join: gm in GroupMember,
        on: gm.group_id == g.id,
        where: gm.user_id == ^user_id,
        preload: [:members]

    Repo.all(query)
  end

  def group_member?(user_id, group_id) do
    Repo.exists?(from gm in GroupMember, where: gm.group_id == ^group_id and gm.user_id == ^user_id)
  end

  def list_sessions(%User{id: user_id}) do
    Repo.all(from s in Session, where: s.user_id == ^user_id, order_by: [desc: s.inserted_at])
  end

  def revoke_session(%User{id: user_id}, session_id) do
    Repo.delete_all(from s in Session, where: s.user_id == ^user_id and s.id == ^session_id)
    :ok
  end

  def revoke_all_sessions(%User{id: user_id}) do
    Repo.delete_all(from s in Session, where: s.user_id == ^user_id)
    :ok
  end

  def online_users do
    Presence.active_users()
  end
end
