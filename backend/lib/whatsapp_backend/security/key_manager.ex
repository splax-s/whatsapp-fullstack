defmodule WhatsappBackend.Security.KeyManager do
  @moduledoc "Deterministic key derivation per chat for encryption simulation."

  @secret Application.compile_env(:whatsapp_backend, :encryption_secret, :crypto.strong_rand_bytes(32))

  def key_for_chat(chat_id) when is_binary(chat_id) do
    :crypto.hash(:sha256, chat_id <> @secret) |> binary_part(0, 32)
  end
end
