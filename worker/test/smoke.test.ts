import { describe, it, expect } from 'vitest';
import { env } from 'cloudflare:test';
import type { Env } from '../src/env';

describe('smoke', () => {
  it('has a database with seeded countries', async () => {
    const row = await (env as unknown as Env).DB.prepare('SELECT COUNT(*) AS n FROM countries').first<{ n: number }>();
    expect(row?.n).toBeGreaterThan(200);
  });
});
