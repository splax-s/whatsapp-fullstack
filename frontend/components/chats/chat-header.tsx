"use client";

import { User } from '@/types/user';
import { Button } from '@/components/ui/button';
import { Pin, PinOff } from 'lucide-react';
import { otherParticipantId } from '@/lib/chat-helpers';
import { cn } from '@/lib/utils';

interface ChatHeaderProps {
  chatId: string;
  currentUser: User;
  contacts: User[];
  isPinned: boolean;
  onPin: () => void;
  onUnpin: () => void;
}

export function ChatHeader({ chatId, currentUser, contacts, isPinned, onPin, onUnpin }: ChatHeaderProps) {
  const otherId = otherParticipantId(chatId, currentUser.id);
  const participant = contacts.find((contact) => contact.id === otherId);
  const displayName = participant?.username ?? participant?.email ?? chatId;

  return (
    <div className="flex items-center justify-between border-b border-border bg-card/60 px-6 py-4">
      <div>
        <h2 className="text-lg font-semibold">{displayName}</h2>
        <p className="text-xs text-muted-foreground">Chat ID: {chatId}</p>
      </div>
      <div className="flex items-center gap-2">
        <Button
          variant="outline"
          size="sm"
          className={cn(isPinned && 'border-primary text-primary')}
          onClick={isPinned ? onUnpin : onPin}
        >
          {isPinned ? (
            <>
              <PinOff className="mr-2 h-4 w-4" /> Unpin
            </>
          ) : (
            <>
              <Pin className="mr-2 h-4 w-4" /> Pin chat
            </>
          )}
        </Button>
      </div>
    </div>
  );
}
