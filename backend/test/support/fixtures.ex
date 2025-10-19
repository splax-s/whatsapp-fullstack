defmodule WhatsappBackend.Fixtures do
  @moduledoc """
  Test helpers for creating database records and returning useful metadata.
  """

  alias WhatsappBackend.Users

  @doc """
  Create and persist a user with randomised credentials.

  Returns a tuple `{user, password}` so callers can authenticate through the API.
  """
  def user_fixture(attrs \\ %{}) do
    attrs = valid_user_attrs(attrs)
    {:ok, user} = Users.register_user(attrs)
    {user, attrs["password"]}
  end

  def valid_user_attrs(attrs \\ %{}) do
    unique = System.unique_integer([:positive])

    base = %{
      "username" => "user#{unique}",
      "email" => "user#{unique}@example.com",
      "password" => "password#{unique}",
      "about" => "Available"
    }

    overrides = stringify_keys(attrs)

    Map.merge(base, overrides, fn _key, base_val, override ->
      if is_nil(override) or override == "" do
        base_val
      else
        override
      end
    end)
  end

  defp stringify_keys(map) do
    Enum.reduce(map, %{}, fn {key, value}, acc ->
      Map.put(acc, to_string(key), value)
    end)
  end
end
