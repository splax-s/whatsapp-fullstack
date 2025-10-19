import type { ReactNode } from 'react';
import { SiteHeader } from '@/components/layout/site-header';
import { cn } from '@/lib/utils';

interface AppShellProps {
  className?: string;
  children: ReactNode;
  showAdminLink?: boolean;
}

export function AppShell({ className, children, showAdminLink = false }: AppShellProps) {
  return (
    <div className={cn('flex min-h-screen flex-col bg-background', className)}>
      <SiteHeader showAdminLink={showAdminLink} />
      <main className="flex-1">
        <div className="container py-8">{children}</div>
      </main>
      <footer className="border-t border-border bg-background/80 py-6 text-sm text-muted-foreground">
        <div className="container flex items-center justify-between">
          <span>&copy; {new Date().getFullYear()} SignalStack</span>
          <span>Built on WhatsApp backend infrastructure</span>
        </div>
      </footer>
    </div>
  );
}
