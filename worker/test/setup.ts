import { beforeAll } from 'vitest';
import { env, applyD1Migrations } from 'cloudflare:test';

beforeAll(async () => {
  const bindings = env as unknown as {
    DB: D1Database;
    TEST_MIGRATIONS?: Array<{ name: string; queries: string[] }>;
  };
  if (bindings.TEST_MIGRATIONS) await applyD1Migrations(bindings.DB, bindings.TEST_MIGRATIONS);
});
