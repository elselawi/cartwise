import { defineConfig } from 'vitest/config';
import { cloudflareTest, readD1Migrations } from '@cloudflare/vitest-plugin';

const migrations = await readD1Migrations('./migrations');

export default defineConfig({
  plugins: [
    cloudflareTest({
      wrangler: { configPath: './wrangler.jsonc' },
      miniflare: {
        bindings: {
          KEY_ENC_SECRET: 'dGVzdC1rZXktZW5jLXNlY3JldC0zMi1ieXRlcy1sb25nISE=',
          JOIN_PEPPER: 'dGVzdC1qb2luLXBlcHBlci0zMi1ieXRlcy1sb25nISE=',
          PUBLIC_ORIGIN: 'http://localhost:8787',
          EMAIL_FROM: 'Cartwise <no-reply@cartwise.test>',
          APP_MIN_VERSION: '1.0.0',
          MAILER: 'log',
          ENVIRONMENT: 'test',
          SCRYPT_N: '1024',
          GOOGLE_CLIENT_ID: 'google-test-client.apps.googleusercontent.com',
          GOOGLE_CLIENT_SECRET: 'google-test-secret',
          TEST_MIGRATIONS: migrations,
        },
      },
    }),
  ],
  test: {
    setupFiles: ['./test/setup.ts'],
    testTimeout: 30000,
    hookTimeout: 30000,
  },
});
