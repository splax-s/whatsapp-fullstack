defmodule WhatsappBackend.Media.Storage do
  @moduledoc "Behaviour for media storage backends."

  @callback put(binary(), String.t(), keyword()) :: {:ok, map()} | {:error, term()}
  @callback signed_url(String.t()) :: {:ok, String.t()} | {:error, term()}
end
