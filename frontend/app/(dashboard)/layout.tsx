import type { Metadata } from 'next';
import '@/app/globals.css';
import { AppShell } from '@/components/layout/app-shell';

export const metadata: Metadata = {
  title: 'Console'
};

export default function DashboardLayout({
  children
}: {
  children: React.ReactNode;
}) {
  return <AppShell className="bg-background">{children}</AppShell>;
}
