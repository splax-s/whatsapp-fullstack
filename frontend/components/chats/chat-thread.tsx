"use client";

import { useEffect, useRef } from 'react';
import type { Message } from '@/types/chat';
import type { User } from '@/types/user';
import { messageText } from '@/lib/chat-helpers';
import { cn } from '@/lib/utils';

interface ChatThreadProps {
  messages: Message[];
  currentUser: User;
}

function formatTimestamp(value: string) {
  try {
    const date = new Date(value);
    return new Intl.DateTimeFormat(undefined, {
      hour: 'numeric',
      minute: 'numeric',
      month: 'short',
      day: 'numeric'
    }).format(date);
  } catch (error) {
    return value;
  }
}

export function ChatThread({ messages, currentUser }: ChatThreadProps) {
  const bottomRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages.length]);

  if (messages.length === 0) {
    return (
      <div className="flex flex-1 flex-col items-center justify-center gap-2 text-center text-sm text-muted-foreground">
        <p>No messages yet.</p>
        <p>Start the conversation by sending a message below.</p>
      </div>
    );
  }

  return (
    <div className="flex flex-1 flex-col gap-3 overflow-y-auto bg-background px-6 py-4">
      {messages.map((message) => {
        const isOwn = message.sender_id === currentUser.id;
        return (
          <div key={message.message_id} className={cn('flex flex-col text-sm', isOwn ? 'items-end' : 'items-start')}>
            <div
              className={cn(
                'max-w-lg rounded-2xl px-4 py-2 shadow-sm',
                isOwn
                  ? 'bg-primary text-primary-foreground'
                  : 'border border-border bg-card text-card-foreground'
              )}
            >
              <p>{messageText(message.content)}</p>
            </div>
            <span className="mt-1 text-xs text-muted-foreground">{formatTimestamp(message.timestamp)}</span>
          </div>
        );
      })}
      <div ref={bottomRef} />
    </div>
  );
}
