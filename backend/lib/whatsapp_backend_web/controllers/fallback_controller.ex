defmodule WhatsappBackendWeb.FallbackController do
  use WhatsappBackendWeb, :controller

  def call(conn, {:error, reason}) do
    conn
    |> put_status(status_from_reason(reason))
    |> json(%{error: message_from_reason(reason)})
  end

  defp status_from_reason(:invalid_credentials), do: :unauthorized
  defp status_from_reason(:not_found), do: :not_found
  defp status_from_reason(:session_persist_failed), do: :internal_server_error
  defp status_from_reason(_), do: :bad_request

  defp message_from_reason(:invalid_credentials), do: "unauthorized"
  defp message_from_reason(reason) when is_atom(reason), do: Atom.to_string(reason)
  defp message_from_reason(reason), do: reason
end
