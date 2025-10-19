"use client";

import { createContext, useCallback, useContext, useMemo, useState, type ReactNode } from 'react';
import * as ToastPrimitive from '@radix-ui/react-toast';
import { cn } from '@/lib/utils';

type ToastVariant = 'default' | 'success' | 'destructive';

type ToastRecord = {
  id: number;
  title?: string;
  description?: string;
  variant?: ToastVariant;
  duration?: number;
};

type ToastContextValue = {
  push: (options: Omit<ToastRecord, 'id'>) => number;
  dismiss: (id: number) => void;
  success: (description: string, title?: string) => number;
  error: (description: string, title?: string) => number;
};

const ToastContext = createContext<ToastContextValue | null>(null);

let toastId = 0;

function getNextToastId() {
  toastId = (toastId + 1) % Number.MAX_SAFE_INTEGER;
  return toastId || Number.MAX_SAFE_INTEGER;
}

export function ToastProvider({ children }: { children: ReactNode }) {
  const [toasts, setToasts] = useState<ToastRecord[]>([]);

  const dismiss = useCallback((id: number) => {
    setToasts((current) => current.filter((toast) => toast.id !== id));
  }, []);

  const push = useCallback((options: Omit<ToastRecord, 'id'>) => {
    const id = getNextToastId();
    setToasts((current) => [...current, { id, ...options }]);
    return id;
  }, []);

  const success = useCallback(
    (description: string, title = 'Success') =>
      push({ title, description, variant: 'success', duration: 4000 }),
    [push]
  );

  const error = useCallback(
    (description: string, title = 'Something went wrong') =>
      push({ title, description, variant: 'destructive', duration: 5000 }),
    [push]
  );

  const value = useMemo(
    () => ({
      push,
      dismiss,
      success,
      error
    }),
    [push, dismiss, success, error]
  );

  return (
    <ToastContext.Provider value={value}>
      <ToastPrimitive.Provider swipeDirection="right">
        {children}
        {toasts.map((toast) => (
          <ToastPrimitive.Root
            key={toast.id}
            open
            onOpenChange={(open) => {
              if (!open) {
                dismiss(toast.id);
              }
            }}
            duration={toast.duration ?? 4500}
            className={cn(
              'pointer-events-auto relative flex w-full min-w-[280px] max-w-sm items-start gap-3 rounded-lg border border-border bg-background px-4 py-3 text-sm shadow-lg transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring',
              toast.variant === 'success' &&
                'border-emerald-400/70 bg-emerald-500/10 text-emerald-900 dark:border-emerald-500/40 dark:bg-emerald-500/20 dark:text-emerald-100',
              toast.variant === 'destructive' &&
                'border-destructive/70 bg-destructive/10 text-destructive dark:border-destructive/40 dark:bg-destructive/20 dark:text-destructive-foreground'
            )}
          >
            <span
              className={cn(
                'mt-1 inline-flex h-2 w-2 shrink-0 rounded-full bg-foreground/40',
                toast.variant === 'success' && 'bg-emerald-500',
                toast.variant === 'destructive' && 'bg-destructive'
              )}
            />
            <div className="flex flex-1 flex-col gap-1">
              {toast.title && (
                <ToastPrimitive.Title className="font-medium leading-none">
                  {toast.title}
                </ToastPrimitive.Title>
              )}
              {toast.description && (
                <ToastPrimitive.Description className="text-sm text-muted-foreground">
                  {toast.description}
                </ToastPrimitive.Description>
              )}
            </div>
            <ToastPrimitive.Close
              aria-label="Dismiss"
              className="rounded-md px-1 text-lg leading-none text-muted-foreground transition hover:bg-foreground/10"
            >
              ×
            </ToastPrimitive.Close>
          </ToastPrimitive.Root>
        ))}
        <ToastViewport />
      </ToastPrimitive.Provider>
    </ToastContext.Provider>
  );
}

export function useToast() {
  const context = useContext(ToastContext);
  if (!context) {
    throw new Error('useToast must be used within a ToastProvider');
  }
  return context;
}

function ToastViewport() {
  return (
    <ToastPrimitive.Viewport className="fixed top-4 right-4 z-[1100] flex max-h-screen w-full max-w-sm flex-col gap-2" />
  );
}
