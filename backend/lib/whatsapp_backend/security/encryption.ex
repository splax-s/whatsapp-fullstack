defmodule WhatsappBackend.Security.Encryption do
  @moduledoc "AES-GCM encryption helpers to simulate end-to-end encryption."

  @aad "whatsapp-backend"
  @iv_length 12
  @key_length 32

  def generate_key do
    :crypto.strong_rand_bytes(@key_length)
  end

  def encrypt(plaintext, key) when is_binary(plaintext) and is_binary(key) do
    iv = :crypto.strong_rand_bytes(@iv_length)
    {ciphertext, tag} = :crypto.crypto_one_time_aead(:aes_256_gcm, key, iv, plaintext, @aad, true)
    Base.encode64(iv <> tag <> ciphertext)
  end

  def decrypt(ciphertext, key) when is_binary(ciphertext) and is_binary(key) do
    with {:ok, data} <- Base.decode64(ciphertext),
         <<iv::binary-size(@iv_length), tag::binary-size(16), payload::binary>> <- data,
         {:ok, plaintext} <- decrypt_payload(payload, key, iv, tag) do
      plaintext
    else
      _ -> raise ArgumentError, "invalid ciphertext"
    end
  end

  defp decrypt_payload(payload, key, iv, tag) do
    try do
      {:ok, :crypto.crypto_one_time_aead(:aes_256_gcm, key, iv, payload, @aad, tag, false)}
    rescue
      _ -> {:error, :decryption_failed}
    end
  end
end
