"use client";

import { ButtonHTMLAttributes } from 'react';
import { Moon, Sun } from 'lucide-react';
import { cn } from '@/lib/utils';
import { useTheme } from './theme-provider';

export function ThemeToggle({ className, ...props }: ButtonHTMLAttributes<HTMLButtonElement>) {
  const { theme, toggleTheme } = useTheme();

  return (
    <button
      type="button"
      onClick={toggleTheme}
      className={cn(
        'relative inline-flex h-9 w-9 items-center justify-center rounded-md border border-input bg-background text-foreground shadow-sm transition-colors hover:bg-muted focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2',
        className
      )}
      aria-label="Toggle theme"
      {...props}
    >
      <Sun
        className={cn(
          'h-4 w-4 rotate-0 scale-100 transition-all',
          theme === 'dark' && 'rotate-90 scale-0'
        )}
      />
      <Moon
        className={cn(
          'absolute h-4 w-4 rotate-90 scale-0 transition-all',
          theme === 'dark' && 'rotate-0 scale-100'
        )}
      />
      <span className="sr-only">Toggle theme</span>
    </button>
  );
}
