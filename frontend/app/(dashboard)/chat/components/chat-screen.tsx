"use client";

import { useEffect, useMemo, useRef } from 'react';
import { useRouter } from 'next/navigation';
import { ChatSidebar } from '@/components/chats/chat-sidebar';
import { ChatHeader } from '@/components/chats/chat-header';
import { ChatThread } from '@/components/chats/chat-thread';
import { MessageComposer } from '@/components/chats/message-composer';
import { Button } from '@/components/ui/button';
import { useSessionStore } from '@/store/session';
import { useChatStore } from '@/store/chat';
import { chatIdForUsers } from '@/lib/chat-helpers';

export default function ChatScreen() {
  const router = useRouter();
  const user = useSessionStore((state) => state.user);
  const accessToken = useSessionStore((state) => state.accessToken);
  const hydrateSession = useSessionStore((state) => state.hydrate);
  const refreshSession = useSessionStore((state) => state.refresh);
  const logout = useSessionStore((state) => state.logout);

  const contacts = useChatStore((state) => state.contacts);
  const pins = useChatStore((state) => state.pins);
  const messagesMap = useChatStore((state) => state.messages);
  const selectedChatId = useChatStore((state) => state.selectedChatId);
  const isLoadingContacts = useChatStore((state) => state.isLoadingContacts);
  const isLoadingMessages = useChatStore((state) => state.isLoadingMessages);
  const error = useChatStore((state) => state.error);
  const loadContacts = useChatStore((state) => state.loadContacts);
  const selectChat = useChatStore((state) => state.selectChat);
  const sendMessage = useChatStore((state) => state.sendMessage);
  const pinChat = useChatStore((state) => state.pinChat);
  const unpinChat = useChatStore((state) => state.unpinChat);
  const clearChat = useChatStore((state) => state.clear);

  const hasLoadedContacts = useRef(false);

  useEffect(() => {
    hydrateSession();
  }, [hydrateSession]);

  useEffect(() => {
    if (!user) {
      router.replace('/login');
      return;
    }
  }, [user, router]);

  useEffect(() => {
    if (!accessToken || hasLoadedContacts.current) return;
    hasLoadedContacts.current = true;
    refreshSession();
    loadContacts();
  }, [accessToken, loadContacts, refreshSession]);

  useEffect(() => {
    return () => {
      clearChat();
    };
  }, [clearChat]);

  useEffect(() => {
    if (!user) return;
    if (selectedChatId) return;
    if (pins.length > 0) {
      selectChat(pins[0].chat_id);
      return;
    }
    if (contacts.length > 0) {
      const initialChatId = chatIdForUsers(user.id, contacts[0].id);
      selectChat(initialChatId);
    }
  }, [user, contacts, pins, selectChat, selectedChatId]);

  const messages = useMemo(() => (selectedChatId ? messagesMap[selectedChatId] ?? [] : []), [messagesMap, selectedChatId]);

  if (!user) {
    return null;
  }

  return (
    <div className="flex h-[calc(100vh-4rem)] w-full overflow-hidden">
      <ChatSidebar
        currentUser={user}
        contacts={contacts}
        pins={pins}
        selectedChatId={selectedChatId}
        onSelectChat={(chatId) => selectChat(chatId)}
        onPinChat={(chatId) => pinChat(chatId)}
        onUnpinChat={(chatId) => unpinChat(chatId)}
      />
      <section className="flex flex-1 flex-col">
        {selectedChatId ? (
          <>
            <ChatHeader
              chatId={selectedChatId}
              currentUser={user}
              contacts={contacts}
              isPinned={pins.some((pin) => pin.chat_id === selectedChatId)}
              onPin={() => pinChat(selectedChatId)}
              onUnpin={() => unpinChat(selectedChatId)}
            />
            {isLoadingMessages ? (
              <div className="flex flex-1 items-center justify-center text-sm text-muted-foreground">
                Loading conversation…
              </div>
            ) : (
              <ChatThread messages={messages} currentUser={user} />
            )}
            <MessageComposer
              onSend={(text) => sendMessage(selectedChatId, { text })}
              disabled={isLoadingMessages || !selectedChatId}
            />
          </>
        ) : (
          <div className="flex flex-1 flex-col items-center justify-center gap-4 text-center">
            {isLoadingContacts ? (
              <p className="text-sm text-muted-foreground">Loading contacts…</p>
            ) : (
              <>
                <p className="text-lg font-semibold">No chat selected</p>
                <p className="max-w-sm text-sm text-muted-foreground">
                  Select a contact from the left sidebar to start a conversation or pin frequently used chats for quick access.
                </p>
              </>
            )}
          </div>
        )}
        <div className="flex items-center justify-between border-t border-border bg-card/50 px-6 py-3 text-xs text-muted-foreground">
          {error ? <span className="text-destructive">{error}</span> : <span>Messages are end-to-end encrypted via Cassandra storage.</span>}
          <Button
            variant="ghost"
            size="sm"
            onClick={() => {
              logout();
              clearChat();
              router.replace('/login');
            }}
          >
            Sign out
          </Button>
        </div>
      </section>
    </div>
  );
}
