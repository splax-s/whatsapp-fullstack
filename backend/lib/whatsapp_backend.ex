defmodule WhatsappBackend do
  @moduledoc """
  Root context aggregator exposing operations consumed by the web layer.
  """

  alias WhatsappBackend.Auth
  alias WhatsappBackend.Users
  alias WhatsappBackend.Chat
  alias WhatsappBackend.Admin
  alias WhatsappBackend.Media

  defdelegate register_user(attrs), to: Users, as: :register_user
  defdelegate authenticate_user(attrs), to: Auth, as: :authenticate_user
  defdelegate refresh_session(token), to: Auth, as: :refresh_session
  defdelegate update_profile(user, attrs), to: Users, as: :update_profile
  defdelegate list_contacts(user), to: Users, as: :list_contacts
  defdelegate block_user(user, target), to: Users, as: :block_user
  defdelegate unblock_user(target), to: Users, as: :unblock_user
  defdelegate ban_user(user_id), to: Users, as: :ban_user
  defdelegate unban_user(user_id), to: Users, as: :unban_user
  defdelegate list_sessions(user), to: Users, as: :list_sessions
  defdelegate revoke_session(user, session_id), to: Users, as: :revoke_session
  defdelegate revoke_all_sessions(user), to: Users, as: :revoke_all_sessions
  defdelegate online_users(), to: Users, as: :online_users

  defdelegate send_message(sender, params), to: Chat, as: :send_message
  defdelegate load_chat_history(chat_id, opts \\ []), to: Chat, as: :load_chat_history
  defdelegate mark_read(user, chat_id, message_ids), to: Chat, as: :mark_read
  defdelegate manage_group(user, attrs), to: Chat, as: :manage_group
  defdelegate delete_message(chat_id, message_id), to: Chat, as: :delete_message
  defdelegate react_to_message(user, chat_id, message_id, reaction), to: Chat, as: :react_to_message
  defdelegate remove_reaction(user, chat_id, message_id), to: Chat, as: :remove_reaction
  defdelegate list_reactions(message_id), to: Chat, as: :list_reactions
  defdelegate star_message(user, chat_id, message_id), to: Chat, as: :star_message
  defdelegate unstar_message(user, chat_id, message_id), to: Chat, as: :unstar_message
  defdelegate list_starred(user), to: Chat, as: :list_starred
  defdelegate pin_chat(user, chat_id, position \\ 0), to: Chat, as: :pin_chat
  defdelegate unpin_chat(user, chat_id), to: Chat, as: :unpin_chat
  defdelegate list_pins(user), to: Chat, as: :list_pins
  defdelegate search_messages(user, query, opts \\ []), to: Chat, as: :search_messages

  defdelegate upload_media(user, file, opts), to: Media, as: :upload_media
  defdelegate signed_media_url(key), to: Media, as: :signed_url

  defdelegate admin_login(attrs), to: Admin, as: :login
  defdelegate admin_dashboard_metrics(), to: Admin, as: :dashboard_metrics
end
