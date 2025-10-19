import type { User } from '@/types/user';

export interface AdminInfo {
  id: string;
  email: string;
  role: string;
}

export interface AdminAuthResponse {
  token: string;
  admin: AdminInfo;
}

export interface AdminTotals {
  users: number;
  chats: number;
  groups: number;
  messages_today: number;
  active_users_today: number;
}

export interface FlaggedMessage {
  id: string;
  message_id: string;
  chat_id: string;
  reason: string;
  status: 'pending' | 'reviewed' | 'removed';
  reported_by: string | null;
  inserted_at: string;
  updated_at: string;
}

export interface AdminDashboardResponse {
  totals: AdminTotals;
  flagged_messages: FlaggedMessage[];
  banned_users: User[];
}
