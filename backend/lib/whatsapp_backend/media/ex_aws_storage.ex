defmodule WhatsappBackend.Media.ExAwsStorage do
  @behaviour WhatsappBackend.Media.Storage

  alias ExAws.S3

  def put(binary, key, opts) do
    bucket = Keyword.fetch!(opts, :bucket)
    put_opts = Keyword.get(opts, :put_opts, [])

    case S3.put_object(bucket, key, binary, put_opts) |> ExAws.request() do
      {:ok, result} -> {:ok, result}
      {:error, reason} -> {:error, reason}
    end
  end

  def signed_url(key) do
    bucket = Application.fetch_env!(:whatsapp_backend, WhatsappBackend.Media.S3) |> Keyword.fetch!(:bucket)

    case S3.presigned_url(ExAws.Config.new(:s3), :get, bucket, key, expires_in: 3600) do
      {:ok, url} -> {:ok, url}
      {:error, reason} -> {:error, reason}
    end
  end
end
