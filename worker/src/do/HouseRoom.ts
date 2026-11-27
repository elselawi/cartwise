import { DurableObject } from 'cloudflare:workers';
import type { Env } from '../env';

interface Attachment {
  userId: string;
  houseId: string;
  shopping: boolean;
}

interface SessionLike {
  attachment?: unknown;
  send(data: string): void;
  close(code?: number, reason?: string): void;
}

/**
 * One Durable Object per house. Holds WebSockets only (hibernation API), so
 * idle houses cost nothing. No durable business state lives here.
 */
export class HouseRoom extends DurableObject<Env> {
  override async fetch(request: Request): Promise<Response> {
    const url = new URL(request.url);
    if (url.pathname === '/notify') {
      const body = (await request.json().catch(() => ({}))) as { seq?: number | null; aiState?: string | null };
      if (body.seq != null) this.broadcast({ t: 'seq', seq: body.seq });
      if (body.aiState) this.broadcast({ t: 'ai_state', state: body.aiState });
      return new Response(null, { status: 204 });
    }
    if (url.pathname === '/presence') {
      return Response.json({ online: this.presence() });
    }
    if (url.pathname !== '/connect') return new Response('Not found', { status: 404 });
    if ((request.headers.get('upgrade') ?? '').toLowerCase() !== 'websocket') {
      return new Response('Expected WebSocket', { status: 426 });
    }
    const userId = request.headers.get('x-user-id');
    const houseId = request.headers.get('x-house-id');
    if (!userId || !houseId) return new Response('Unauthorized', { status: 401 });

    const pair = new WebSocketPair();
    const client = pair[0];
    const server = pair[1];
    this.ctx.acceptWebSocket(server);
    const attachment: Attachment = { userId, houseId, shopping: false };
    server.serializeAttachment(attachment);
    server.send(JSON.stringify({ t: 'hello', houseId }));
    this.broadcastPresence();
    return new Response(null, { status: 101, webSocket: client });
  }

  override async webSocketMessage(ws: WebSocket, message: string | ArrayBuffer): Promise<void> {
    if (typeof message !== 'string') return;
    let data: unknown;
    try {
      data = JSON.parse(message);
    } catch {
      return;
    }
    if (!data || typeof data !== 'object') return;
    const msg = data as { t?: string; shopping?: boolean };
    if (msg.t === 'hello') {
      const attachment = (ws.deserializeAttachment() as Attachment | null) ?? null;
      if (attachment) {
        attachment.shopping = Boolean(msg.shopping);
        ws.serializeAttachment(attachment);
        this.broadcastPresence();
      }
    } else if (msg.t === 'ping') {
      ws.send(JSON.stringify({ t: 'pong' }));
    }
  }

  override async webSocketClose(ws: WebSocket): Promise<void> {
    try {
      ws.close(1000, 'closed');
    } catch {
      // already closed
    }
    this.broadcastPresence();
  }

  override async webSocketError(ws: WebSocket): Promise<void> {
    try {
      ws.close(1011, 'error');
    } catch {
      // ignore
    }
    this.broadcastPresence();
  }

  private broadcast(message: Record<string, unknown>): void {
    const payload = JSON.stringify(message);
    for (const ws of this.ctx.getWebSockets()) {
      try {
        ws.send(payload);
      } catch {
        // stale socket; close event will clean up
      }
    }
  }

  private presence(): Array<{ userId: string; shopping: boolean }> {
    const seen = new Map<string, boolean>();
    for (const ws of this.ctx.getWebSockets()) {
      const attachment = ws.deserializeAttachment() as Attachment | null;
      if (!attachment) continue;
      seen.set(attachment.userId, seen.get(attachment.userId) || attachment.shopping);
    }
    return [...seen.entries()].map(([userId, shopping]) => ({ userId, shopping }));
  }

  private broadcastPresence(): void {
    this.broadcast({ t: 'presence', online: this.presence() });
  }
}
