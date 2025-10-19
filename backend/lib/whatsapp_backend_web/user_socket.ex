defmodule WhatsappBackendWeb.UserSocket do
  use Phoenix.Socket

  channel "chat:*", WhatsappBackendWeb.ChatChannel

  def connect(%{"token" => token}, socket, _connect_info) do
    with {:ok, current_user, _claims} <- WhatsappBackend.Guardian.resource_from_token(token) do
      {:ok, assign(socket, :current_user, current_user)}
    else
      _ -> :error
    end
  end

  def connect(_params, _socket, _connect_info), do: :error

  def id(socket), do: "users_socket:#{socket.assigns.current_user.id}"
end
