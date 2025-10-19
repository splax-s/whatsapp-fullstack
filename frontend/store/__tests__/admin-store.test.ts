/// <reference types="vitest" />

import { beforeEach, describe, expect, it, vi } from 'vitest';
import { useAdminStore } from '@/store/admin';
import { apiFetch, ApiError } from '@/lib/api';

vi.mock('@/lib/api', async () => {
  const actual = await vi.importActual<typeof import('@/lib/api')>('@/lib/api');
  return {
    ...actual,
    apiFetch: vi.fn()
  };
});

const apiFetchMock = vi.mocked(apiFetch);

function resetAdminStore() {
  useAdminStore.setState({
    admin: null,
    token: null,
    metrics: null,
    isAuthenticating: false,
    isLoadingDashboard: false,
    error: null
  });

  useAdminStore.persist?.clearStorage?.();

  if (typeof localStorage !== 'undefined') {
    localStorage.clear();
  }
}

describe('useAdminStore', () => {
  beforeEach(() => {
    resetAdminStore();
    vi.clearAllMocks();
  });

  it('logs in and stores admin credentials', async () => {
    const admin = { id: '1', email: 'ops@example.com', role: 'superadmin' };
    apiFetchMock.mockResolvedValueOnce({ admin, token: 'jwt123' });

    await useAdminStore.getState().login({ email: admin.email, password: 'secret' });

    const state = useAdminStore.getState();

    expect(apiFetchMock).toHaveBeenCalledWith(
      '/api/admin/login',
      expect.objectContaining({
        method: 'POST',
        body: { email: admin.email, password: 'secret' }
      })
    );
    expect(state.admin).toEqual(admin);
    expect(state.token).toBe('jwt123');
    expect(state.isAuthenticating).toBe(false);
    expect(state.error).toBeNull();
  });

  it('surfaces API failures during login', async () => {
    apiFetchMock.mockRejectedValueOnce(new ApiError(401, { error: 'invalid_credentials' }));

    await expect(
      useAdminStore.getState().login({ email: 'ops@example.com', password: 'bad-pass' })
    ).rejects.toBeInstanceOf(ApiError);

    const state = useAdminStore.getState();
    expect(state.admin).toBeNull();
    expect(state.token).toBeNull();
    expect(state.isAuthenticating).toBe(false);
    expect(state.error).toContain('401');
  });

  it('fetches dashboard metrics when authenticated', async () => {
    const metrics = {
      totals: {
        users: 42,
        chats: 8,
        groups: 3,
        messages_today: 1200,
        active_users_today: 20
      },
      flagged_messages: [],
      banned_users: []
    };

    useAdminStore.setState({ token: 'jwt123' });
    apiFetchMock.mockResolvedValueOnce(metrics);

    await useAdminStore.getState().fetchDashboard();

    expect(apiFetchMock).toHaveBeenCalledWith(
      '/api/admin/dashboard',
      expect.objectContaining({ token: 'jwt123' })
    );
    expect(useAdminStore.getState().metrics).toEqual(metrics);
  });
});
