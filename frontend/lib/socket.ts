import { SOCKET_BASE_URL } from '@/lib/config';
import type { Message } from '@/types/chat';
import type { Socket, Channel } from 'phoenix';
import { Socket as PhoenixSocket } from 'phoenix';

export type ChatEventHandlers = {
  onNewMessage?: (message: Message & { meta?: unknown }) => void;
  onMessageSent?: (payload: Record<string, unknown>) => void;
  onMessageDeleted?: (payload: Record<string, unknown>) => void;
  onReactionAdded?: (payload: Record<string, unknown>) => void;
  onReactionRemoved?: (payload: Record<string, unknown>) => void;
  onTyping?: (payload: Record<string, unknown>) => void;
};

let socket: Socket | null = null;
const chatChannels = new Map<string, Channel>();

export function ensureSocket(token: string) {
  if (socket) {
    return socket;
  }

  socket = new PhoenixSocket(`${SOCKET_BASE_URL}/socket`, {
    params: { token }
  });
  socket.connect();
  return socket;
}

export function disconnectSocket() {
  chatChannels.forEach((channel) => channel.leave());
  chatChannels.clear();
  socket?.disconnect();
  socket = null;
}

export function joinChatChannel(chatId: string, token: string, handlers: ChatEventHandlers = {}) {
  const existing = chatChannels.get(chatId);
  if (existing) {
    return existing;
  }

  const activeSocket = ensureSocket(token);
  const channel = activeSocket.channel(`chat:${chatId}`);

  if (handlers.onNewMessage) channel.on('new_message', handlers.onNewMessage);
  if (handlers.onMessageSent) channel.on('message_sent', handlers.onMessageSent);
  if (handlers.onMessageDeleted) channel.on('message_deleted', handlers.onMessageDeleted);
  if (handlers.onReactionAdded) channel.on('reaction_added', handlers.onReactionAdded);
  if (handlers.onReactionRemoved) channel.on('reaction_removed', handlers.onReactionRemoved);
  if (handlers.onTyping) channel.on('typing', handlers.onTyping);

  channel.join().receive('error', (error: unknown) => console.error('Chat channel join error', chatId, error));

  chatChannels.set(chatId, channel);
  return channel;
}

export function leaveChatChannel(chatId: string) {
  const channel = chatChannels.get(chatId);
  if (!channel) return;
  channel.leave();
  chatChannels.delete(chatId);
}
