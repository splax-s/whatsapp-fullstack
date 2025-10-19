import { API_BASE_URL, API_TIMEOUT_MS } from '@/lib/config';

export class ApiError extends Error {
  constructor(public status: number, public body: unknown, message?: string) {
    super(message ?? `API request failed with status ${status}`);
  }
}

export interface ApiRequestOptions extends Omit<RequestInit, 'body' | 'headers'> {
  token?: string | null;
  retry?: boolean;
  headers?: HeadersInit;
  body?: unknown;
}

async function withTimeout<T>(promise: Promise<T>, timeout = API_TIMEOUT_MS): Promise<T> {
  return new Promise<T>((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error('Request timed out')), timeout);
    promise
      .then((value) => {
        clearTimeout(timer);
        resolve(value);
      })
      .catch((error) => {
        clearTimeout(timer);
        reject(error);
      });
  });
}

function resolveBody(body: unknown, headers: Headers) {
  if (body == null) return undefined;

  if (
    body instanceof URLSearchParams ||
    body instanceof FormData ||
    body instanceof Blob ||
    body instanceof ArrayBuffer ||
    ArrayBuffer.isView(body as ArrayBufferView)
  ) {
    return body as BodyInit;
  }

  if (typeof body === 'string') {
    if (!headers.has('Content-Type')) {
      headers.set('Content-Type', 'text/plain;charset=UTF-8');
    }
    return body;
  }

  if (!headers.has('Content-Type')) {
    headers.set('Content-Type', 'application/json');
  }

  return JSON.stringify(body);
}

export async function apiFetch<T>(path: string, options: ApiRequestOptions = {}): Promise<T> {
  const { token, headers, body, ...rest } = options;

  const requestHeaders = new Headers(headers ?? {});

  if (token) {
    requestHeaders.set('Authorization', `Bearer ${token}`);
  }

  const response = await withTimeout(
    fetch(`${API_BASE_URL}${path}`, {
      ...rest,
      headers: requestHeaders,
      body: resolveBody(body, requestHeaders)
    })
  );

  if (!response.ok) {
    let payload: unknown = null;
    try {
      payload = await response.json();
    } catch (error) {
      // ignore
    }
    throw new ApiError(response.status, payload);
  }

  if (response.status === 204) {
    return undefined as T;
  }

  try {
    return (await response.json()) as T;
  } catch (error) {
    return undefined as T;
  }
}
