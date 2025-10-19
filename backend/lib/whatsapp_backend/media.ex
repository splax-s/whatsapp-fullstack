defmodule WhatsappBackend.Media do
  @moduledoc "Media upload and retrieval via MinIO/S3."

  alias WhatsappBackend.Users.User

  @max_bytes 20 * 1024 * 1024

  def upload_media(%User{id: user_id}, %{path: path, filename: filename, content_type: content_type} = _upload, opts) do
    with :ok <- check_size(path),
         {:ok, binary} <- File.read(path) do
      key = build_key(user_id, opts[:chat_id], filename)
      put_opts = [acl: :private, content_type: content_type, meta: [{"origin", "chat"}]]

      case storage().put(binary, key, bucket: bucket(), put_opts: put_opts) do
        {:ok, _} ->
          with {:ok, url} <- storage().signed_url(key) do
            {:ok, %{key: key, url: url}}
          end

        {:error, reason} -> {:error, reason}
      end
    end
  end

  def signed_url(key) do
    with {:ok, url} <- storage().signed_url(key) do
      url
    end
  end

  defp build_key(user_id, chat_id, filename) do
    segments = [user_id, chat_id || "misc", DateTime.utc_now() |> DateTime.to_unix() |> Integer.to_string(), filename]
    Enum.join(segments, "/")
  end

  defp check_size(path) do
    with {:ok, %{size: size}} <- File.stat(path),
         true <- size <= @max_bytes do
      :ok
    else
      _ -> {:error, :file_too_large}
    end
  end

  defp bucket, do: Keyword.fetch!(config(), :bucket)

  defp config, do: Application.fetch_env!(:whatsapp_backend, WhatsappBackend.Media.S3)

  defp storage, do: Application.get_env(:whatsapp_backend, :media_storage, WhatsappBackend.Media.ExAwsStorage)
end
