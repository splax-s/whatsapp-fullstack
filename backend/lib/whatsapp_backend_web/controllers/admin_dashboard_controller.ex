defmodule WhatsappBackendWeb.AdminDashboardController do
  use WhatsappBackendWeb, :controller

  import Ecto.Query

  alias WhatsappBackend.Admin
  alias WhatsappBackend.Users
  alias WhatsappBackend.Chat
  alias WhatsappBackend.Admin.FlaggedMessage
  alias WhatsappBackend.Repo

  action_fallback WhatsappBackendWeb.FallbackController

  def dashboard(conn, _params) do
    metrics = Admin.dashboard_metrics()
    json(conn, metrics)
  end

  def broadcast(conn, %{"message" => message}) do
    Phoenix.PubSub.broadcast(WhatsappBackend.PubSub, "broadcast", {:broadcast, message})
    send_resp(conn, :no_content, "")
  end

  def ban_user(conn, %{"user_id" => user_id}) do
    with {:ok, _} <- Users.ban_user(user_id) do
      send_resp(conn, :no_content, "")
    end
  end

  def flag_message(conn, params) do
    changeset = FlaggedMessage.changeset(%FlaggedMessage{}, params)

    with {:ok, flag} <- Repo.insert(changeset) do
      json(conn, %{flag: flag})
    end
  end

  def delete_message(conn, %{"id" => message_id, "chat_id" => chat_id}) do
    Chat.delete_message(chat_id, message_id)
    Repo.delete_all(from f in FlaggedMessage, where: f.message_id == ^message_id)
    send_resp(conn, :no_content, "")
  end
end
