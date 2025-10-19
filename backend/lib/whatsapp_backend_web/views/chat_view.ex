defmodule WhatsappBackendWeb.ChatView do
  use WhatsappBackendWeb, :view

  def render("messages.json", %{messages: messages}) do
    %{messages: Enum.map(messages, &serialize_message/1)}
  end

  def render("message.json", payload) do
    serialize_message(payload)
  end

  def render("reactions.json", %{reactions: reactions}) do
    %{reactions: Enum.map(reactions, &serialize_reaction/1)}
  end

  def render("starred.json", %{starred: starred}) do
    %{starred: Enum.map(starred, &serialize_starred/1)}
  end

  def render("pins.json", %{pins: pins}) do
    %{pins: Enum.map(pins, &serialize_pin/1)}
  end

  defp serialize_message(message) do
    %{
      chat_id: message.chat_id,
      message_id: message.message_id,
      sender_id: message.sender_id,
      content: message.content,
      type: message.type,
      timestamp: message.timestamp,
      status: message.status
    }
  end

  defp serialize_reaction(reaction) do
    %{
      id: reaction.id,
      message_id: reaction.message_id,
      chat_id: reaction.chat_id,
      user_id: reaction.user_id,
      reaction: reaction.reaction |> to_string(),
      inserted_at: reaction.inserted_at
    }
  end

  defp serialize_starred(star) do
    %{
      id: star.id,
      message_id: star.message_id,
      chat_id: star.chat_id,
      user_id: star.user_id,
      inserted_at: star.inserted_at
    }
  end

  defp serialize_pin(pin) do
    %{
      id: pin.id,
      chat_id: pin.chat_id,
      user_id: pin.user_id,
      position: pin.position,
      inserted_at: pin.inserted_at
    }
  end
end
