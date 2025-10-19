defmodule WhatsappBackendWeb.MediaController do
  use WhatsappBackendWeb, :controller

  alias WhatsappBackend
  alias Guardian.Plug, as: GuardianPlug
  alias Plug.Upload

  action_fallback WhatsappBackendWeb.FallbackController

  def upload(conn, %{"file" => %Upload{} = upload} = params) do
    user = GuardianPlug.current_resource(conn)
    opts = [chat_id: Map.get(params, "chat_id")]

    with {:ok, payload} <- WhatsappBackend.upload_media(user, upload, opts) do
      json(conn, payload)
    end
  end

  def signed_url(conn, %{"key" => key}) do
    url = WhatsappBackend.signed_media_url(key)
    json(conn, %{url: url})
  end
end
