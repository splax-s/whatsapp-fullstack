import Link from 'next/link';
import { AppShell } from '@/components/layout/app-shell';
import { Button } from '@/components/ui/button';

export default function HomePage() {
  return (
    <AppShell>
      <section className="grid gap-10 md:grid-cols-2">
        <div className="space-y-6">
          <span className="rounded-full border border-border px-3 py-1 text-xs uppercase text-muted-foreground">
            Release Preview
          </span>
          <h1 className="text-4xl font-semibold tracking-tight sm:text-5xl">
            Real-time messaging built for operations teams.
          </h1>
          <p className="text-lg text-muted-foreground">
            SignalStack pairs a hardened Elixir backend with a modern web experience.
            Streamline incident response, customer support, and broadcast messaging over
            WhatsApp-grade infrastructure.
          </p>
          <div className="flex flex-wrap gap-4">
            <Button asChild size="lg">
              <Link href="/register">Start free trial</Link>
            </Button>
            <Button variant="outline" size="lg" asChild>
              <Link href="/login">Get started</Link>
            </Button>
          </div>
        </div>
        <div className="rounded-xl border border-border bg-card p-6 shadow-sm">
          <h2 className="text-lg font-semibold">Operational insights</h2>
          <p className="mt-2 text-sm text-muted-foreground">
            Live delivery metrics, channel health, and agent performance—fully backed by
            Cassandra, Postgres, and Phoenix.
          </p>
          <div className="mt-6 grid gap-4 sm:grid-cols-2">
            <div className="rounded-lg border border-border bg-background p-4">
              <span className="text-xs text-muted-foreground">Messages / min</span>
              <p className="mt-2 text-2xl font-semibold">3,248</p>
              <p className="text-xs text-emerald-600 dark:text-emerald-400">+12% vs. last hour</p>
            </div>
            <div className="rounded-lg border border-border bg-background p-4">
              <span className="text-xs text-muted-foreground">Delivery rate</span>
              <p className="mt-2 text-2xl font-semibold">99.4%</p>
              <p className="text-xs text-muted-foreground">Across 4 regions</p>
            </div>
            <div className="rounded-lg border border-border bg-background p-4">
              <span className="text-xs text-muted-foreground">Active agents</span>
              <p className="mt-2 text-2xl font-semibold">128</p>
              <p className="text-xs text-muted-foreground">Concurrent conversations</p>
            </div>
            <div className="rounded-lg border border-border bg-background p-4">
              <span className="text-xs text-muted-foreground">WhatsApp status</span>
              <p className="mt-2 text-2xl font-semibold text-emerald-600 dark:text-emerald-400">Healthy</p>
              <p className="text-xs text-muted-foreground">Last updated 2m ago</p>
            </div>
          </div>
        </div>
      </section>
    </AppShell>
  );
}
