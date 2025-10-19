"use client";

import { FormEvent, useEffect, useRef, useState } from 'react';
import type { Route } from 'next';
import { useRouter } from 'next/navigation';
import { AppShell } from '@/components/layout/app-shell';
import { Button } from '@/components/ui/button';
import { useToast } from '@/components/ui/toast';
import { useAdminStore } from '@/store/admin';
import type { FlaggedMessage } from '@/types/admin';
import { cn } from '@/lib/utils';

function formatNumber(value: number) {
  return new Intl.NumberFormat().format(value);
}

function formatDate(value: string) {
  try {
    return new Intl.DateTimeFormat(undefined, {
      month: 'short',
      day: 'numeric',
      hour: 'numeric',
      minute: 'numeric'
    }).format(new Date(value));
  } catch (error) {
    return value;
  }
}

const ADMIN_LOGIN_ROUTE = '/admin/login' as Route;
const DASHBOARD_REFRESH_INTERVAL = 30_000;

export default function AdminDashboardPage() {
  const router = useRouter();
  const { success: showSuccessToast, error: showErrorToast } = useToast();
  const {
    admin,
    metrics,
    isLoadingDashboard,
    error: dashboardError,
    hydrate,
    fetchDashboard,
    logout,
    broadcast,
    banUser,
    deleteMessage
  } = useAdminStore();

  const [broadcastMessage, setBroadcastMessage] = useState('');
  const [banUserId, setBanUserId] = useState('');
  const hasFetchedRef = useRef(false);

  useEffect(() => {
    hydrate();
  }, [hydrate]);

  useEffect(() => {
    if (!admin) {
      router.replace(ADMIN_LOGIN_ROUTE);
      return;
    }

    if (!hasFetchedRef.current) {
      hasFetchedRef.current = true;
      fetchDashboard();
    }
  }, [admin, fetchDashboard, router]);

  useEffect(() => {
    if (!admin) {
      return;
    }

    const intervalId = window.setInterval(() => {
      if (document.visibilityState === 'visible') {
        fetchDashboard();
      }
    }, DASHBOARD_REFRESH_INTERVAL);

    return () => window.clearInterval(intervalId);
  }, [admin, fetchDashboard]);

  const totals = metrics?.totals;
  const flagged = metrics?.flagged_messages ?? [];
  const banned = metrics?.banned_users ?? [];

  const handleBroadcast = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    if (!broadcastMessage.trim()) return;
    try {
      await broadcast(broadcastMessage.trim());
      showSuccessToast('Broadcast dispatched to all operators.', 'Broadcast sent');
      setBroadcastMessage('');
    } catch (error) {
      console.error('broadcast failed', error);
      showErrorToast('Failed to send broadcast message.', 'Broadcast failed');
    }
  };

  const handleBanUser = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    if (!banUserId.trim()) return;
    try {
      await banUser(banUserId.trim());
      showSuccessToast(`User ${banUserId.trim()} banned successfully.`, 'User banned');
      setBanUserId('');
    } catch (error) {
      console.error('ban user failed', error);
      showErrorToast('Failed to ban user. Please try again.', 'Ban failed');
    }
  };

  const handleDeleteMessage = async (flag: FlaggedMessage) => {
    try {
      await deleteMessage(flag);
      showSuccessToast('Flagged message deleted.', 'Message removed');
    } catch (error) {
      console.error('delete message failed', error);
      showErrorToast('Could not delete message. Please retry.', 'Delete failed');
    }
  };

  useEffect(() => {
    if (dashboardError) {
      showErrorToast(dashboardError, 'Admin dashboard error');
    }
  }, [dashboardError, showErrorToast]);

  if (!admin) {
    return null;
  }

  return (
    <AppShell>
      <div className="space-y-8">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div>
            <h1 className="text-3xl font-semibold tracking-tight">Admin dashboard</h1>
            <p className="text-sm text-muted-foreground">
              Monitor message throughput, queues, and agent activity in real time.
            </p>
          </div>
          <div className="flex flex-wrap items-center gap-2">
            <Button variant="outline" onClick={() => fetchDashboard()} disabled={isLoadingDashboard}>
              {isLoadingDashboard ? 'Refreshing…' : 'Reload data'}
            </Button>
            <Button
              variant="ghost"
              onClick={() => {
                logout();
                router.replace(ADMIN_LOGIN_ROUTE);
              }}
            >
              Sign out
            </Button>
          </div>
        </div>

        <section className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
          <MetricTile title="Total users" value={totals ? formatNumber(totals.users) : '—'} />
          <MetricTile title="Active chats" value={totals ? formatNumber(totals.chats) : '—'} />
          <MetricTile title="Groups" value={totals ? formatNumber(totals.groups) : '—'} />
          <MetricTile
            title="Messages today"
            value={totals ? formatNumber(totals.messages_today) : '—'}
            subtitle={totals ? `${formatNumber(totals.active_users_today)} active users` : undefined}
          />
        </section>

        <section className="grid gap-6 lg:grid-cols-2">
          <div className="space-y-4 rounded-xl border border-border bg-card p-6 shadow-sm">
            <header>
              <h2 className="text-lg font-semibold">Broadcast message</h2>
              <p className="text-sm text-muted-foreground">
                Send an announcement to every connected operator channel.
              </p>
            </header>
            <form className="space-y-3" onSubmit={handleBroadcast}>
              <textarea
                value={broadcastMessage}
                onChange={(event) => setBroadcastMessage(event.target.value)}
                placeholder="System maintenance scheduled at 02:00 UTC…"
                className="h-32 w-full resize-none rounded-md border border-input bg-background px-3 py-2 text-sm shadow-sm focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
              />
              <div className="flex justify-end">
                <Button type="submit" disabled={!broadcastMessage.trim()}>
                  Dispatch broadcast
                </Button>
              </div>
            </form>
          </div>

          <div className="space-y-4 rounded-xl border border-border bg-card p-6 shadow-sm">
            <header>
              <h2 className="text-lg font-semibold">Ban user</h2>
              <p className="text-sm text-muted-foreground">
                Immediately revoke access for a rogue or compromised account.
              </p>
            </header>
            <form className="space-y-3" onSubmit={handleBanUser}>
              <input
                value={banUserId}
                onChange={(event) => setBanUserId(event.target.value)}
                placeholder="User UUID"
                className="w-full rounded-md border border-input bg-background px-3 py-2 text-sm shadow-sm focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
              />
              <div className="flex justify-end">
                <Button type="submit" disabled={!banUserId.trim()} variant="destructive">
                  Ban user
                </Button>
              </div>
            </form>
          </div>
        </section>

        <section className="rounded-xl border border-border bg-card p-6 shadow-sm">
          <header className="mb-4 flex items-center justify-between">
            <div>
              <h2 className="text-lg font-semibold">Flagged messages</h2>
              <p className="text-sm text-muted-foreground">
                Highest priority moderation queue pulled directly from Cassandra.
              </p>
            </div>
            <span className="rounded-full bg-amber-500/10 px-3 py-1 text-xs font-medium text-amber-600">
              {flagged.length} pending
            </span>
          </header>
          <div className="space-y-3">
            {flagged.length === 0 && <EmptyState message="No flagged messages. All clear!" />}
            {flagged.map((flag) => (
              <div key={flag.id} className="rounded-lg border border-border bg-background p-4 shadow-sm">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div>
                    <p className="text-sm font-semibold">Message {flag.message_id}</p>
                    <p className="text-xs text-muted-foreground">Chat: {flag.chat_id}</p>
                  </div>
                  <span
                    className={cn(
                      'rounded-full px-2 py-0.5 text-xs font-medium uppercase',
                      flag.status === 'pending' && 'bg-amber-500/10 text-amber-600',
                      flag.status === 'reviewed' && 'bg-blue-500/10 text-blue-600',
                      flag.status === 'removed' && 'bg-rose-500/10 text-rose-600'
                    )}
                  >
                    {flag.status}
                  </span>
                </div>
                <p className="mt-3 text-sm">{flag.reason}</p>
                <div className="mt-3 flex flex-wrap items-center justify-between gap-2 text-xs text-muted-foreground">
                  <span>Reported by: {flag.reported_by ?? 'unknown'}</span>
                  <span>{formatDate(flag.inserted_at)}</span>
                </div>
                <div className="mt-4 flex flex-wrap gap-2">
                  <Button variant="destructive" size="sm" onClick={() => handleDeleteMessage(flag)}>
                    Delete message
                  </Button>
                </div>
              </div>
            ))}
          </div>
        </section>

        <section className="rounded-xl border border-border bg-card p-6 shadow-sm">
          <header className="mb-4">
            <h2 className="text-lg font-semibold">Banned users</h2>
            <p className="text-sm text-muted-foreground">Snapshot of recently blocked accounts.</p>
          </header>
          <div className="space-y-2">
            {banned.length === 0 && <EmptyState message="No users are currently banned." />}
            {banned.map((user) => (
              <div key={user.id} className="flex flex-wrap items-center justify-between rounded-md border border-border bg-background px-4 py-3 text-sm">
                <div>
                  <p className="font-medium">{user.username ?? user.email}</p>
                  <p className="text-xs text-muted-foreground">User ID: {user.id}</p>
                </div>
                <span className="text-xs text-muted-foreground">Last seen {user.last_seen ?? 'n/a'}</span>
              </div>
            ))}
          </div>
        </section>

        {dashboardError && (
          <div className="rounded-lg border border-destructive/40 bg-destructive/10 px-4 py-3 text-sm text-destructive">
            {dashboardError}
          </div>
        )}
      </div>
    </AppShell>
  );
}

function MetricTile({ title, value, subtitle }: { title: string; value: string; subtitle?: string }) {
  return (
    <div className="rounded-xl border border-border bg-card p-6 shadow-sm">
      <p className="text-xs font-medium uppercase tracking-wide text-muted-foreground">{title}</p>
      <p className="mt-3 text-3xl font-semibold">{value}</p>
      {subtitle && <p className="mt-1 text-xs text-muted-foreground">{subtitle}</p>}
    </div>
  );
}

function EmptyState({ message }: { message: string }) {
  return (
    <div className="rounded-md border border-dashed border-border px-4 py-6 text-center text-sm text-muted-foreground">
      {message}
    </div>
  );
}
