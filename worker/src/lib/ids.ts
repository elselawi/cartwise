import { sha256 } from '@noble/hashes/sha2.js';
import { hmac } from '@noble/hashes/hmac.js';

const CROCKFORD = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

function encodeBase32(bytes: Uint8Array): string {
  let bits = 0;
  let value = 0;
  let out = '';
  for (const byte of bytes) {
    value = (value << 8) | byte;
    bits += 8;
    while (bits >= 5) {
      out += CROCKFORD[(value >>> (bits - 5)) & 31];
      bits -= 5;
    }
  }
  if (bits > 0) out += CROCKFORD[(value << (5 - bits)) & 31];
  return out;
}

let lastMs = -1;
let lastRandom = new Uint8Array(10);

/** A monotonic ULID: 10 chars of time + 16 chars of randomness. */
export function ulid(now: number = Date.now()): string {
  const timeChars = new Array<string>(10);
  let t = now;
  for (let i = 9; i >= 0; i--) {
    timeChars[i] = CROCKFORD[t % 32]!;
    t = Math.floor(t / 32);
  }
  if (now === lastMs) {
    // Increment the previous randomness so ids created in the same millisecond sort.
    for (let i = lastRandom.length - 1; i >= 0; i--) {
      if (lastRandom[i]! < 255) {
        lastRandom[i] = lastRandom[i]! + 1;
        break;
      }
      lastRandom[i] = 0;
    }
  } else {
    lastRandom = new Uint8Array(10);
    crypto.getRandomValues(lastRandom);
    lastMs = now;
  }
  return timeChars.join('') + encodeBase32(lastRandom).slice(0, 16);
}

export function isUlid(value: string): boolean {
  return /^[0-9A-HJKMNP-TV-Z]{26}$/.test(value);
}

export function randomBytes(n: number): Uint8Array {
  const b = new Uint8Array(n);
  crypto.getRandomValues(b);
  return b;
}

export function toBase64Url(bytes: Uint8Array): string {
  let binary = '';
  for (const b of bytes) binary += String.fromCharCode(b);
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

export function fromBase64Url(value: string): Uint8Array {
  const normal = value.replace(/-/g, '+').replace(/_/g, '/');
  const padded = normal + '='.repeat((4 - (normal.length % 4)) % 4);
  const binary = atob(padded);
  const out = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) out[i] = binary.charCodeAt(i);
  return out;
}

export function toBase64(bytes: Uint8Array): string {
  let binary = '';
  for (const b of bytes) binary += String.fromCharCode(b);
  return btoa(binary);
}

export function fromBase64(value: string): Uint8Array {
  const binary = atob(value);
  const out = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) out[i] = binary.charCodeAt(i);
  return out;
}

export function randomToken(bytes = 32): string {
  return toBase64Url(randomBytes(bytes));
}

export function sha256Hex(input: string | Uint8Array): string {
  const data = typeof input === 'string' ? new TextEncoder().encode(input) : input;
  return Array.from(sha256(data), (b) => b.toString(16).padStart(2, '0')).join('');
}

export function hmacSha256Hex(secret: string, input: string): string {
  const key = new TextEncoder().encode(secret);
  return Array.from(hmac(sha256, key, new TextEncoder().encode(input)), (b) =>
    b.toString(16).padStart(2, '0'),
  ).join('');
}

export function base32Key(bytes: Uint8Array): string {
  return encodeBase32(bytes);
}

/** Constant-time string comparison for hex digests and tokens. */
export function timingSafeEqual(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

const CROCKFORD_LOOKUP = new Map<string, number>();
for (let i = 0; i < CROCKFORD.length; i++) CROCKFORD_LOOKUP.set(CROCKFORD[i]!, i);
CROCKFORD_LOOKUP.set('O', 0);
CROCKFORD_LOOKUP.set('I', 1);
CROCKFORD_LOOKUP.set('L', 1);
CROCKFORD_LOOKUP.set('U', 27);

/** Accepts "ABCD-EFGH", lower case, and Crockford look-alikes. Returns 8 chars or null. */
export function normalizeInviteCode(input: string): string | null {
  const cleaned = input.replace(/[^A-Za-z0-9]/g, '').toUpperCase();
  if (cleaned.length !== 8) return null;
  let out = '';
  for (const ch of cleaned) {
    const v = CROCKFORD_LOOKUP.get(ch);
    if (v === undefined) return null;
    out += CROCKFORD[v]!;
  }
  return out;
}

/** Invite codes are stored only as an HMAC. */
export function inviteHash(pepper: string, code: string): string {
  const normalized = normalizeInviteCode(code);
  if (!normalized) return '';
  return hmacSha256Hex(pepper, `cartwise:invite:${normalized}`);
}

export function newInviteCode(): string {
  // 40 bits of entropy, rendered in Crockford base32.
  const raw = encodeBase32(randomBytes(5)).slice(0, 8);
  return `${raw.slice(0, 4)}-${raw.slice(4)}`;
}

export function formatInviteCode(code: string): string {
  const compact = code.replace(/-/g, '');
  return `${compact.slice(0, 4)}-${compact.slice(4)}`;
}
