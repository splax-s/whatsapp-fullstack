"use client";

import Link from 'next/link';
import { ThemeToggle } from '@/components/theme-toggle';
import { cn } from '@/lib/utils';

interface SiteHeaderProps {
  className?: string;
  showAdminLink?: boolean;
}

export function SiteHeader({ className, showAdminLink = false }: SiteHeaderProps) {
  return (
    <header
      className={cn(
        'sticky top-0 z-50 w-full border-b border-border bg-background/80 backdrop-blur-sm',
        className
      )}
    >
      <div className="container flex h-16 items-center justify-between">
        <Link href="/" className="flex items-center space-x-2">
          <span className="text-lg font-semibold">SignalStack</span>
        </Link>
        <nav className="flex items-center gap-4">
          {showAdminLink && (
            <Link
              href="/admin"
              className="text-sm font-medium text-muted-foreground transition-colors hover:text-foreground"
            >
              Admin
            </Link>
          )}
          <ThemeToggle />
        </nav>
      </div>
    </header>
  );
}
