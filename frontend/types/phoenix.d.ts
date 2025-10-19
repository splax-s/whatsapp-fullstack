declare module 'phoenix' {
  export interface SocketOptions {
    params?: Record<string, unknown>;
    timeout?: number;
    heartbeatIntervalMs?: number;
    reconnectAfterMs?: (tries: number) => number;
  }

  export type ChannelBindingCallback = (payload: any, ref?: string, joinRef?: string) => void;

  export class Channel {
    constructor(topic: string, params?: Record<string, unknown>, socket?: Socket);
    join(timeout?: number): this;
    leave(timeout?: number): this;
    on(event: string, callback: ChannelBindingCallback): void;
    off(event: string, callback: ChannelBindingCallback): void;
    push(event: string, payload: Record<string, unknown>, timeout?: number): this;
    receive(status: 'ok' | 'error' | 'timeout', callback: ChannelBindingCallback): this;
  }

  export class Socket {
    constructor(endpoint: string, options?: SocketOptions);
    connect(): void;
    disconnect(callback?: () => void, code?: number, reason?: string): void;
    channel(topic: string, params?: Record<string, unknown>): Channel;
  }
}
