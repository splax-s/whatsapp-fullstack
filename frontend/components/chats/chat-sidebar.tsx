"use client";

import { useMemo, useState } from 'react';
import { PinnedChat } from '@/types/chat';
import type { User } from '@/types/user';
import { chatIdForUsers, otherParticipantId } from '@/lib/chat-helpers';
import { cn } from '@/lib/utils';
import { Pin, PinOff, Search } from 'lucide-react';
import { Button } from '@/components/ui/button';

interface ChatSidebarProps {
  currentUser: User;
  contacts: User[];
  pins: PinnedChat[];
  selectedChatId: string | null;
  onSelectChat: (chatId: string) => void;
  onPinChat: (chatId: string) => void;
  onUnpinChat: (chatId: string) => void;
}

export function ChatSidebar({
  currentUser,
  contacts,
  pins,
  selectedChatId,
  onSelectChat,
  onPinChat,
  onUnpinChat
}: ChatSidebarProps) {
  const [query, setQuery] = useState('');

  const filteredContacts = useMemo(() => {
    if (!query) return contacts;
    return contacts.filter((contact) => {
      const haystack = `${contact.username ?? ''} ${contact.email ?? ''}`.toLowerCase();
      return haystack.includes(query.toLowerCase());
    });
  }, [contacts, query]);

  const pinnedItems = useMemo(() => {
    return pins
      .map((pin) => {
        const otherId = otherParticipantId(pin.chat_id, currentUser.id);
        const contact = contacts.find((user) => user.id === otherId);
        return { pin, contact };
      })
      .filter((item) => item.contact);
  }, [pins, contacts, currentUser.id]);

  return (
    <aside className="flex h-full w-full max-w-xs flex-col border-r border-border bg-card/40">
      <div className="border-b border-border p-4">
        <h2 className="text-lg font-semibold">Conversations</h2>
        <p className="text-xs text-muted-foreground">Connected as {currentUser.username ?? currentUser.email}</p>
        <div className="mt-4 flex items-center rounded-md border border-input bg-background px-2 py-1 text-sm">
          <Search className="mr-2 h-4 w-4 text-muted-foreground" />
          <input
            className="flex-1 bg-transparent outline-none"
            placeholder="Search contacts"
            value={query}
            onChange={(event) => setQuery(event.target.value)}
          />
        </div>
      </div>
      <div className="flex-1 overflow-y-auto">
        {pinnedItems.length > 0 && (
          <div className="px-4 py-3">
            <h3 className="mb-2 text-xs font-semibold uppercase text-muted-foreground">Pinned</h3>
            <div className="space-y-1">
              {pinnedItems.map(({ pin, contact }) => (
                <button
                  key={pin.id}
                  onClick={() => onSelectChat(pin.chat_id)}
                  className={cn(
                    'flex w-full items-center justify-between rounded-md px-3 py-2 text-left text-sm transition hover:bg-muted',
                    selectedChatId === pin.chat_id && 'bg-primary/10 text-primary'
                  )}
                >
                  <div>
                    <p className="font-medium">{contact?.username ?? contact?.email}</p>
                    <p className="text-xs text-muted-foreground">Pinned position {pin.position}</p>
                  </div>
                  <Button
                    variant="ghost"
                    size="icon"
                    className="h-8 w-8"
                    onClick={(event) => {
                      event.stopPropagation();
                      onUnpinChat(pin.chat_id);
                    }}
                  >
                    <PinOff className="h-4 w-4" />
                  </Button>
                </button>
              ))}
            </div>
          </div>
        )}
        <div className="px-4 py-3">
          <h3 className="mb-2 text-xs font-semibold uppercase text-muted-foreground">Contacts</h3>
          <div className="space-y-1">
            {filteredContacts.map((contact) => {
              const chatId = chatIdForUsers(currentUser.id, contact.id);
              const isPinned = pins.some((pin) => pin.chat_id === chatId);
              return (
                <button
                  key={contact.id}
                  onClick={() => onSelectChat(chatId)}
                  className={cn(
                    'flex w-full items-center justify-between rounded-md px-3 py-2 text-left text-sm transition hover:bg-muted',
                    selectedChatId === chatId && 'bg-primary/10 text-primary'
                  )}
                >
                  <div>
                    <p className="font-medium">{contact.username ?? contact.email}</p>
                    <p className="text-xs text-muted-foreground">{contact.about ?? 'No status set'}</p>
                  </div>
                  <Button
                    variant="ghost"
                    size="icon"
                    className="h-8 w-8"
                    onClick={(event) => {
                      event.stopPropagation();
                      if (isPinned) {
                        onUnpinChat(chatId);
                      } else {
                        onPinChat(chatId);
                      }
                    }}
                  >
                    <Pin className={cn('h-4 w-4', isPinned && 'fill-current text-primary')} />
                  </Button>
                </button>
              );
            })}
            {filteredContacts.length === 0 && (
              <p className="rounded-md border border-dashed border-border px-3 py-6 text-center text-xs text-muted-foreground">
                No contacts matched your search.
              </p>
            )}
          </div>
        </div>
      </div>
    </aside>
  );
}
