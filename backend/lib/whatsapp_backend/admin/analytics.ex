defmodule WhatsappBackend.Admin.Analytics do
  @moduledoc "Aggregation for admin dashboard metrics."

  import Ecto.Query
  alias WhatsappBackend.Repo
  alias WhatsappBackend.Users.{User, Group}
  alias WhatsappBackend.Chat.MessageIndex
  alias WhatsappBackend.Admin.{MetricSnapshot, FlaggedMessage}

  def dashboard_metrics do
    latest = Repo.one(from m in MetricSnapshot, order_by: [desc: m.date], limit: 1)
  total_users = Repo.aggregate(from(u in User, where: u.is_blocked == false), :count, :id)
  active_chats = Repo.one(from mi in MessageIndex, select: count(fragment("DISTINCT ?", mi.chat_id)))
    groups = Repo.aggregate(Group, :count, :id)

    flagged = Repo.all(from f in FlaggedMessage, where: f.status == :pending, limit: 20, order_by: [desc: f.inserted_at])
    banned_users = Repo.all(from u in User, where: u.is_blocked == true, limit: 20)

    %{
      totals: %{
        users: total_users,
        chats: active_chats,
        groups: groups,
        messages_today: latest && latest.total_messages || 0,
        active_users_today: latest && latest.active_users || 0
      },
      flagged_messages: flagged,
      banned_users: banned_users
    }
  end
end
