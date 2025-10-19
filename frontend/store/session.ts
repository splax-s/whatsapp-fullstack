"use client";

import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { apiFetch, ApiError } from '@/lib/api';
import type { AuthResponse, User } from '@/types/user';

interface SessionState {
  user: User | null;
  accessToken: string | null;
  refreshToken: string | null;
  expiresAt: number | null;
  isAuthenticating: boolean;
  error: string | null;
  login: (params: { email: string; password: string }) => Promise<void>;
  register: (params: { email: string; password: string; username?: string }) => Promise<void>;
  refresh: () => Promise<void>;
  logout: () => void;
  hydrate: () => void;
}

function computeExpiry(expiresInSeconds: number) {
  return Date.now() + expiresInSeconds * 1000 - 10_000; // refresh slightly early
}

const useSessionStoreBase = create<SessionState>()(
  persist(
    (set, get) => ({
      user: null,
      accessToken: null,
      refreshToken: null,
      expiresAt: null,
      isAuthenticating: false,
      error: null,
      async login({ email, password }) {
        set({ isAuthenticating: true, error: null });
        try {
          const response = await apiFetch<AuthResponse>('/api/auth/login', {
            method: 'POST',
            body: { email, password }
          });
          set({
            user: response.user,
            accessToken: response.access_token,
            refreshToken: response.refresh_token,
            expiresAt: computeExpiry(response.expires_in),
            isAuthenticating: false
          });
        } catch (error) {
          const message = error instanceof ApiError ? `Login failed (${error.status})` : 'Login failed';
          set({ error: message, isAuthenticating: false });
          throw error;
        }
      },
      async register({ email, password, username }) {
        set({ isAuthenticating: true, error: null });
        try {
          const response = await apiFetch<AuthResponse>('/api/auth/register', {
            method: 'POST',
            body: {
              email,
              password,
              username
            }
          });
          set({
            user: response.user,
            accessToken: response.access_token,
            refreshToken: response.refresh_token,
            expiresAt: computeExpiry(response.expires_in),
            isAuthenticating: false
          });
        } catch (error) {
          const message = error instanceof ApiError ? `Registration failed (${error.status})` : 'Registration failed';
          set({ error: message, isAuthenticating: false });
          throw error;
        }
      },
      async refresh() {
        const { refreshToken, expiresAt } = get();
        if (!refreshToken) return;
        if (expiresAt && Date.now() < expiresAt) return;

        try {
          const response = await apiFetch<AuthResponse>('/api/auth/refresh', {
            method: 'POST',
            body: { refresh_token: refreshToken }
          });
          set({
            user: response.user,
            accessToken: response.access_token,
            refreshToken: response.refresh_token,
            expiresAt: computeExpiry(response.expires_in)
          });
        } catch (error) {
          console.error('Session refresh failed', error);
          set({ user: null, accessToken: null, refreshToken: null, expiresAt: null });
        }
      },
      logout() {
        set({ user: null, accessToken: null, refreshToken: null, expiresAt: null, error: null });
      },
      hydrate() {
        const state = get();
        if (state.expiresAt && Date.now() > state.expiresAt) {
          set({ accessToken: null });
        }
      }
    }),
    {
      name: 'signalstack-session',
      partialize: (state) => ({
        user: state.user,
        accessToken: state.accessToken,
        refreshToken: state.refreshToken,
        expiresAt: state.expiresAt
      })
    }
  )
);

export const useSessionStore = useSessionStoreBase;

export const selectSession = () => useSessionStore.getState();
export const selectAccessToken = () => useSessionStore.getState().accessToken;
export const selectCurrentUser = () => useSessionStore.getState().user;