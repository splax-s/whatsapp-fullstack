"use client";

import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { apiFetch, ApiError } from '@/lib/api';
import type { AdminAuthResponse, AdminDashboardResponse, AdminInfo, FlaggedMessage } from '@/types/admin';

interface AdminState {
  admin: AdminInfo | null;
  token: string | null;
  metrics: AdminDashboardResponse | null;
  isAuthenticating: boolean;
  isLoadingDashboard: boolean;
  error: string | null;
  login: (params: { email: string; password: string }) => Promise<void>;
  logout: () => void;
  hydrate: () => void;
  fetchDashboard: () => Promise<void>;
  broadcast: (message: string) => Promise<void>;
  banUser: (userId: string) => Promise<void>;
  deleteMessage: (flag: FlaggedMessage) => Promise<void>;
}

export const useAdminStore = create<AdminState>()(
  persist(
    (set, get) => ({
      admin: null,
      token: null,
      metrics: null,
      isAuthenticating: false,
      isLoadingDashboard: false,
      error: null,
      async login({ email, password }) {
        set({ isAuthenticating: true, error: null });
        try {
          const response = await apiFetch<AdminAuthResponse>('/api/admin/login', {
            method: 'POST',
            body: { email, password }
          });
          set({
            admin: response.admin,
            token: response.token,
            isAuthenticating: false,
            error: null
          });
        } catch (error) {
          const message = error instanceof ApiError ? `Admin login failed (${error.status})` : 'Admin login failed';
          set({ isAuthenticating: false, error: message });
          throw error;
        }
      },
      logout() {
        set({ admin: null, token: null, metrics: null, error: null });
      },
      hydrate() {
        const { token } = get();
        if (!token) {
          set({ admin: null, metrics: null });
        }
      },
      async fetchDashboard() {
        const { token } = get();
        if (!token) return;
        set({ isLoadingDashboard: true, error: null });
        try {
          const metrics = await apiFetch<AdminDashboardResponse>('/api/admin/dashboard', {
            token
          });
          set({ metrics, isLoadingDashboard: false });
        } catch (error) {
          console.error('fetchDashboard failed', error);
          set({ isLoadingDashboard: false, error: 'Failed to load admin metrics' });
        }
      },
      async broadcast(message) {
        const { token } = get();
        if (!token) return;
        await apiFetch('/api/admin/broadcast', {
          method: 'POST',
          token,
          body: { message }
        });
      },
      async banUser(userId) {
        const { token } = get();
        if (!token) return;
        await apiFetch('/api/admin/ban', {
          method: 'POST',
          token,
          body: { user_id: userId }
        });
        await get().fetchDashboard();
      },
      async deleteMessage(flag) {
        const { token } = get();
        if (!token) return;
        await apiFetch(`/api/admin/messages/${flag.message_id}`, {
          method: 'DELETE',
          token,
          body: { chat_id: flag.chat_id }
        });
        await get().fetchDashboard();
      }
    }),
    {
      name: 'signalstack-admin-session',
      partialize: (state) => ({
        admin: state.admin,
        token: state.token
      })
    }
  )
);

export const selectAdminStore = () => useAdminStore.getState();
