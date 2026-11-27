import { scrypt } from '@noble/hashes/scrypt.js';
import { hkdf } from '@noble/hashes/hkdf.js';
import { sha256 } from '@noble/hashes/sha2.js';
import { fromBase64, fromBase64Url, randomBytes, timingSafeEqual, toBase64 } from './ids';
import { HttpError } from './errors';

const DEFAULT_N = 65536;
const R = 8;
const P = 2;
const DKLEN = 32;

/** scrypt$N$r$p$salt_b64$hash_b64 */
export async function hashPassword(password: string, n = DEFAULT_N): Promise<string> {
  const salt = randomBytes(16);
  const key = await scryptAsync(password, salt, n, R, P);
  return `scrypt$${n}$${R}$${P}$${toBase64(salt)}$${toBase64(key)}`;
}

export async function verifyPassword(stored: string, password: string): Promise<boolean> {
  const parts = stored.split('$');
  if (parts.length !== 6 || parts[0] !== 'scrypt') return false;
  const n = Number(parts[1]);
  const r = Number(parts[2]);
  const p = Number(parts[3]);
  if (!Number.isFinite(n) || !Number.isFinite(r) || !Number.isFinite(p)) return false;
  if (n < 1024 || n > 1 << 20 || r < 1 || r > 32 || p < 1 || p > 16) return false;
  const salt = fromBase64(parts[4]!);
  const expected = fromBase64(parts[5]!);
  const actual = await scryptAsync(password, salt, n, r, p, expected.length);
  return timingSafeEqual(
    Array.from(expected, (b) => b.toString(16).padStart(2, '0')).join(''),
    Array.from(actual, (b) => b.toString(16).padStart(2, '0')).join(''),
  );
}

async function scryptAsync(
  password: string,
  salt: Uint8Array,
  n: number,
  r: number,
  p: number,
  dkLen = DKLEN,
): Promise<Uint8Array> {
  try {
    return await scrypt(password, salt, { N: n, r, p, dkLen, maxmem: 512 * 1024 * 1024 });
  } catch (e) {
    throw new HttpError(500, 'server_error', `scrypt failed: ${(e as Error).message}`);
  }
}

export async function aesKey(secret: Uint8Array, houseId: string): Promise<CryptoKey> {
  const derived = hkdf(sha256, secret, new Uint8Array(0), new TextEncoder().encode(`cartwise:key:${houseId}`), 32);
  return crypto.subtle.importKey('raw', derived, 'AES-GCM', false, ['encrypt', 'decrypt']);
}

export async function encryptHouseKey(
  secret: string,
  houseId: string,
  plaintext: string,
): Promise<Uint8Array> {
  const raw = typeof secret === 'string' && secret.length > 0 ? fromBase64Url(secret) : new Uint8Array();
  const keyMaterial = raw.length === 32 ? raw : new TextEncoder().encode(secret);
  const key = await aesKey(keyMaterial, houseId);
  const iv = randomBytes(12);
  const ct = new Uint8Array(
    await crypto.subtle.encrypt({ name: 'AES-GCM', iv }, key, new TextEncoder().encode(plaintext)),
  );
  const out = new Uint8Array(iv.length + ct.length);
  out.set(iv, 0);
  out.set(ct, iv.length);
  return out;
}

export async function decryptHouseKey(
  secret: string,
  houseId: string,
  blob: ArrayBuffer | Uint8Array,
): Promise<string> {
  const bytes = blob instanceof Uint8Array ? blob : new Uint8Array(blob);
  const iv = bytes.slice(0, 12);
  const ct = bytes.slice(12);
  if (iv.length !== 12 || ct.length < 16) throw new Error('ciphertext too short');
  const raw = typeof secret === 'string' && secret.length > 0 ? fromBase64Url(secret) : new Uint8Array();
  const keyMaterial = raw.length === 32 ? raw : new TextEncoder().encode(secret);
  const key = await aesKey(keyMaterial, houseId);
  const pt = await crypto.subtle.decrypt({ name: 'AES-GCM', iv }, key, ct);
  return new TextDecoder().decode(pt);
}
