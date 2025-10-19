defmodule WhatsappBackendWeb.ChatChannel do
  use WhatsappBackendWeb, :channel

  alias WhatsappBackend.Chat

  def join("chat:" <> chat_id, _params, socket) do
    {:ok, assign(socket, :chat_id, chat_id)}
  end

  def handle_in("send_message", params, %{assigns: %{current_user: user, chat_id: chat_id}} = socket) do
    params = Map.put(params, "chat_id", chat_id)

    case Chat.send_message(user, params) do
      {:ok, message} -> {:reply, {:ok, message}, socket}
      {:error, reason} -> {:reply, {:error, %{reason: inspect(reason)}}, socket}
    end
  end

  def handle_in("typing", _params, %{assigns: %{current_user: user, chat_id: chat_id}} = socket) do
    Chat.typing(chat_id, user)
    {:noreply, socket}
  end
end
