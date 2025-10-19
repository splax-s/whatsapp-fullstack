export type MessageContent = string | Record<string, unknown>;

export type MessageStatus = 'sent' | 'delivered' | 'seen' | 'unknown';

export interface Message {
  chat_id: string;
  message_id: string;
  sender_id: string;
  content: MessageContent;
  type: 'text' | 'image' | 'video' | 'audio' | 'document';
  timestamp: string;
  status: MessageStatus;
}

export interface Reaction {
  id: string;
  message_id: string;
  chat_id: string;
  user_id: string;
  reaction: string;
  inserted_at: string;
}

export interface StarredMessage {
  id: string;
  message_id: string;
  chat_id: string;
  user_id: string;
  inserted_at: string;
}

export interface PinnedChat {
  id: string;
  chat_id: string;
  user_id: string;
  position: number;
  inserted_at: string;
}

export interface MessageListResponse {
  messages: Message[];
}

export interface ReactionsResponse {
  reactions: Reaction[];
}

export interface PinsResponse {
  pins: PinnedChat[];
}

export interface StarredResponse {
  starred: StarredMessage[];
}
