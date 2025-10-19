import type { Metadata } from 'next';
import './globals.css';
import { cn } from '@/lib/utils';
import { fontMono, fontSans } from '@/lib/fonts';
import { ThemeProvider } from '@/components/theme-provider';
import { ToastProvider } from '@/components/ui/toast';

export const metadata: Metadata = {
  title: {
    default: 'SignalStack',
    template: '%s | SignalStack'
  },
  description: 'Operational messenger for teams built on the WhatsApp backend.'
};

export default function RootLayout({
  children
}: {
  children: React.ReactNode;
}) {
  return (
  <html lang="en" className="light" suppressHydrationWarning>
      <body
        className={cn(
          'min-h-screen bg-background font-sans text-foreground antialiased',
          fontSans.variable,
          fontMono.variable
        )}
      >
        <ThemeProvider>
          <ToastProvider>{children}</ToastProvider>
        </ThemeProvider>
      </body>
    </html>
  );
}
