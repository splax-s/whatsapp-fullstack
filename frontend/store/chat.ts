"use client";

import { create } from 'zustand';
import { devtools } from 'zustand/middleware';
import { apiFetch } from '@/lib/api';
import { joinChatChannel, leaveChatChannel } from '@/lib/socket';
import { chatIdForUsers, messageText, sortMessages } from '@/lib/chat-helpers';
import type { Message, MessageListResponse, PinsResponse, PinnedChat } from '@/types/chat';
import type { User } from '@/types/user';
import { selectSession } from '@/store/session';

interface ChatState {
  contacts: User[];
  pins: PinnedChat[];
  messages: Record<string, Message[]>;
  selectedChatId: string | null;
  isLoadingContacts: boolean;
  isLoadingMessages: boolean;
  typingIndicators: Record<string, boolean>;
  error: string | null;
  loadContacts: () => Promise<void>;
  selectChat: (chatId: string) => Promise<void>;
  loadMessages: (chatId: string) => Promise<void>;
  sendMessage: (chatId: string, payload: { text: string }) => Promise<void>;
  pinChat: (chatId: string) => Promise<void>;
  unpinChat: (chatId: string) => Promise<void>;
  clear: () => void;
}

function appendMessage(state: ChatState, chatId: string, message: Message) {
  const existing = state.messages[chatId] ?? [];
  const next = sortMessages([...existing, message]);
  return {
    ...state.messages,
    [chatId]: next
  };
}

export const useChatStore = create<ChatState>()(
  devtools((set, get) => ({
    contacts: [],
    pins: [],
    messages: {},
    selectedChatId: null,
    isLoadingContacts: false,
    isLoadingMessages: false,
    typingIndicators: {},
    error: null,
    async loadContacts() {
      const { accessToken } = selectSession();
      if (!accessToken) return;
      set({ isLoadingContacts: true, error: null });
      try {
        const response = await apiFetch<{ contacts: User[] }>('/api/users/contacts', {
          token: accessToken
        });
        const pins = await apiFetch<PinsResponse>('/api/chats/pins', { token: accessToken });
        set({ contacts: response.contacts, pins: pins.pins, isLoadingContacts: false });
      } catch (error) {
        console.error('loadContacts failed', error);
        set({ isLoadingContacts: false, error: 'Failed to load contacts' });
      }
    },
    async selectChat(chatId) {
      const state = get();
      if (state.selectedChatId === chatId) return;
      if (state.selectedChatId) {
        leaveChatChannel(state.selectedChatId);
      }
      set({ selectedChatId: chatId });
      await get().loadMessages(chatId);

      const { accessToken } = selectSession();
      if (!accessToken) return;

      joinChatChannel(chatId, accessToken, {
        onNewMessage: (payload) => {
          set((current) => ({
            messages: appendMessage(current, chatId, {
              chat_id: chatId,
              message_id: payload.message_id,
              sender_id: payload.sender_id,
              content: payload.content,
              type: payload.type,
              timestamp: payload.timestamp,
              status: payload.status ?? 'sent'
            })
          }));
        }
      });
    },
    async loadMessages(chatId) {
      const { accessToken } = selectSession();
      if (!accessToken) return;
      set({ isLoadingMessages: true });
      try {
        const response = await apiFetch<MessageListResponse>(`/api/chats/${chatId}/messages`, {
          token: accessToken
        });
        set((state) => ({
          messages: {
            ...state.messages,
            [chatId]: sortMessages(response.messages)
          },
          isLoadingMessages: false
        }));
      } catch (error) {
        console.error('loadMessages failed', error);
        set({ isLoadingMessages: false, error: 'Failed to load messages' });
      }
    },
    async sendMessage(chatId, { text }) {
      const { accessToken, user } = selectSession();
      if (!accessToken || !user) return;
      const optimisticMessage: Message = {
        chat_id: chatId,
        message_id: `temp-${Date.now()}`,
        sender_id: user.id,
        content: { text },
        type: 'text',
        timestamp: new Date().toISOString(),
        status: 'sent'
      };
      set((state) => ({
        messages: appendMessage(state, chatId, optimisticMessage)
      }));
      try {
        await apiFetch(`/api/chats/${chatId}/messages`, {
          method: 'POST',
          token: accessToken,
          body: {
            type: 'text',
            content: { text }
          }
        });
      } catch (error) {
        console.error('sendMessage failed', error);
        set((state) => ({
          messages: {
            ...state.messages,
            [chatId]: (state.messages[chatId] ?? []).filter((msg) => msg.message_id !== optimisticMessage.message_id)
          },
          error: 'Failed to send message'
        }));
      }
    },
    async pinChat(chatId) {
      const { accessToken } = selectSession();
      if (!accessToken) return;
      try {
        await apiFetch(`/api/chats/${chatId}/pin`, {
          method: 'POST',
          token: accessToken
        });
        const pins = await apiFetch<PinsResponse>('/api/chats/pins', { token: accessToken });
        set({ pins: pins.pins });
      } catch (error) {
        console.error('pinChat failed', error);
      }
    },
    async unpinChat(chatId) {
      const { accessToken } = selectSession();
      if (!accessToken) return;
      try {
        await apiFetch(`/api/chats/${chatId}/pin`, {
          method: 'DELETE',
          token: accessToken
        });
        const pins = await apiFetch<PinsResponse>('/api/chats/pins', { token: accessToken });
        set({ pins: pins.pins });
      } catch (error) {
        console.error('unpinChat failed', error);
      }
    },
    clear() {
      const state = get();
      if (state.selectedChatId) {
        leaveChatChannel(state.selectedChatId);
      }
      set({
        contacts: [],
        pins: [],
        messages: {},
        selectedChatId: null,
        isLoadingContacts: false,
        isLoadingMessages: false,
        typingIndicators: {},
        error: null
      });
    }
  }))
);

export const selectChatStore = () => useChatStore.getState();
export const selectChatMessages = (chatId: string) => useChatStore.getState().messages[chatId] ?? [];
export const selectContacts = () => useChatStore.getState().contacts;
export const selectPins = () => useChatStore.getState().pins;
export const selectSelectedChatId = () => useChatStore.getState().selectedChatId;

export { chatIdForUsers, messageText };
