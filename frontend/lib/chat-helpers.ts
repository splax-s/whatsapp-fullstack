import type { Message, MessageContent } from '@/types/chat';

export function chatIdForUsers(a: string, b: string) {
  return [a, b].sort().join(':');
}

export function isGroupChat(chatId: string) {
  return chatId.startsWith('group:');
}

export function otherParticipantId(chatId: string, currentUserId: string) {
  if (isGroupChat(chatId)) return null;
  const [first, second] = chatId.split(':');
  return first === currentUserId ? second : first;
}

export function messageText(content: MessageContent): string {
  if (typeof content === 'string') return content;
  if (content && typeof content === 'object') {
    if ('text' in content && typeof content.text === 'string') {
      return content.text;
    }
    if ('message' in content && typeof (content as { message: unknown }).message === 'string') {
      return (content as { message: string }).message;
    }
  }
  return '';
}

export function sortMessages(messages: Message[]) {
  return [...messages].sort((a, b) => new Date(a.timestamp).getTime() - new Date(b.timestamp).getTime());
}
