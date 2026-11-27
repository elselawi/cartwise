/**
 * Hybrid Logical Clock strings: "{13-digit epoch ms}-{counter base36 4}-{node 4}".
 * Compared lexicographically because every part is fixed width.
 */

export function nodeId(): string {
  const alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';
  const bytes = new Uint8Array(4);
  crypto.getRandomValues(bytes);
  return Array.from(bytes, (b) => alphabet[b % alphabet.length]).join('');
}

export function parseHlc(hlc: string): { ms: number; counter: number; node: string } | null {
  if (!/^\d{13}-[0-9a-z]{4}-[0-9a-z]{4}$/.test(hlc)) return null;
  const ms = Number(hlc.slice(0, 13));
  const counter = parseInt(hlc.slice(14, 18), 36);
  if (!Number.isFinite(ms) || !Number.isFinite(counter)) return null;
  return { ms, counter, node: hlc.slice(19) };
}

export function makeHlc(ms: number, counter = 0, node = 'srv0'): string {
  const clampedMs = Math.max(0, Math.min(ms, 9_999_999_999_999));
  const c = Math.max(0, Math.min(counter, 36 ** 4 - 1));
  return `${String(clampedMs).padStart(13, '0')}-${c.toString(36).padStart(4, '0')}-${node}`;
}

/** Server clock: strictly increasing for a single isolate. */
let lastMs = 0;
let counter = 0;
export function serverHlc(now = Date.now()): string {
  if (now > lastMs) {
    lastMs = now;
    counter = 0;
  } else {
    counter++;
    if (counter >= 36 ** 4) {
      lastMs++;
      counter = 0;
    }
  }
  return makeHlc(lastMs, counter, 'srv0');
}

/**
 * A client clock more than 24h in the future is clamped. This prevents a
 * skewed device from winning every future conflict. Returns null when the
 * value is not a valid HLC.
 */
export function clampClientHlc(hlc: string, now = Date.now()): string | null {
  const parsed = parseHlc(hlc);
  if (!parsed) return null;
  const max = now + 24 * 60 * 60 * 1000;
  if (parsed.ms > max) return makeHlc(max, parsed.counter, parsed.node);
  return hlc;
}

/** True when `a` wins over `b` (ties broken by higher node id). */
export function hlcWins(a: string, b: string | null | undefined): boolean {
  if (!b) return true;
  return a > b;
}

export function maxHlc(hlcs: Array<string | null | undefined>): string | null {
  let max: string | null = null;
  for (const h of hlcs) {
    if (!h) continue;
    if (max === null || h > max) max = h;
  }
  return max;
}
