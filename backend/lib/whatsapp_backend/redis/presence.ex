defmodule WhatsappBackend.Redis.Presence do
  @moduledoc "Presence and typing indicator helpers backed by Redis."

  @presence_key "user_presence"
  @typing_key "typing_status"

  def online(user_id) do
    expire = DateTime.utc_now() |> DateTime.add(60, :second) |> DateTime.to_unix()
    command(["ZADD", @presence_key, expire, user_id])
  end

  def offline(user_id) do
    command(["ZREM", @presence_key, user_id])
  end

  def active_users do
    now = DateTime.utc_now() |> DateTime.to_unix()
    command(["ZRANGEBYSCORE", @presence_key, now, "+inf"]) |> normalize()
  end

  def typing(chat_id, user_id) do
    key = typing_key(chat_id)
    expire_at = DateTime.utc_now() |> DateTime.add(10, :second) |> DateTime.to_unix()
    command(["ZADD", key, expire_at, user_id])
  end

  def typing_users(chat_id) do
    key = typing_key(chat_id)
    now = DateTime.utc_now() |> DateTime.to_unix()
    command(["ZRANGEBYSCORE", key, now, "+inf"]) |> normalize()
  end

  defp typing_key(chat_id), do: "#{@typing_key}:#{chat_id}"

  defp command(args) do
    case Redix.command(WhatsappBackend.Redis.Connection, args) do
      {:ok, value} -> value
      {:error, reason} -> raise "Redis command failed: #{inspect(reason)}"
    end
  end

  defp normalize(list) when is_list(list), do: list
  defp normalize(_), do: []
end
