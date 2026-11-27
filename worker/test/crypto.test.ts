import { describe, expect, it } from 'vitest';
import { env } from 'cloudflare:test';
import type { Env } from '../src/env';
import {
  decryptHouseKey,
  encryptHouseKey,
  hashPassword,
  verifyPassword,
} from '../src/lib/crypto';
import { inviteHash, newInviteCode, normalizeInviteCode } from '../src/lib/ids';
import { redact } from '../src/lib/logger';

const bindings = env as unknown as Env;

describe('password hashing', () => {
  it('round-trips and rejects the wrong password', async () => {
    const hash = await hashPassword('correct horse battery', 1024);
    expect(hash.startsWith('scrypt$1024$8$2$')).toBe(true);
    expect(await verifyPassword(hash, 'correct horse battery')).toBe(true);
    expect(await verifyPassword(hash, 'wrong horse battery')).toBe(false);
    expect(await verifyPassword('garbage', 'x')).toBe(false);
  });
});

describe('house key encryption', () => {
  it('round-trips with a per-house derived key', async () => {
    const blob = await encryptHouseKey(bindings.KEY_ENC_SECRET, 'house-a', 'sk-or-v1-secret');
    expect(new TextDecoder().decode(new Uint8Array(blob))).not.toContain('sk-or');
    expect(await decryptHouseKey(bindings.KEY_ENC_SECRET, 'house-a', blob)).toBe('sk-or-v1-secret');
    await expect(decryptHouseKey(bindings.KEY_ENC_SECRET, 'house-b', blob)).rejects.toBeTruthy();
  });

  it('rejects tampered ciphertext', async () => {
    const blob = await encryptHouseKey(bindings.KEY_ENC_SECRET, 'house-a', 'sk-or-v1-secret');
    blob[blob.length - 1] = blob[blob.length - 1]! ^ 0xff;
    await expect(decryptHouseKey(bindings.KEY_ENC_SECRET, 'house-a', blob)).rejects.toBeTruthy();
  });
});

describe('invite codes', () => {
  it('normalizes Crockford look-alikes and hashes at rest', () => {
    expect(normalizeInviteCode('abcd-efgh')).toBe('ABCDEFGH');
    expect(normalizeInviteCode('O0I1L1AB')).toBe('001111AB');
    expect(normalizeInviteCode('too-long-code')).toBeNull();
    const code = newInviteCode();
    expect(code).toMatch(/^[0-9A-HJKMNP-TV-Z]{4}-[0-9A-HJKMNP-TV-Z]{4}$/);
    const hash = inviteHash(bindings.JOIN_PEPPER, code);
    expect(hash).toHaveLength(64);
    expect(hash).not.toContain(code);
    expect(inviteHash(bindings.JOIN_PEPPER, code.toLowerCase())).toBe(hash);
  });
});

describe('log redaction', () => {
  it('never emits key material', () => {
    expect(redact('Authorization: Bearer sk-or-v1-abcdef')).not.toContain('abcdef');
    expect(redact('{"apiKey":"sk-or-v1-xyz"}')).not.toContain('xyz');
  });
});
