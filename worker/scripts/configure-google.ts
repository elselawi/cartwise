/**
 * Sets the Google OAuth Web application credentials on the deployed Worker.
 * Usage: GOOGLE_CLIENT_ID=... GOOGLE_CLIENT_SECRET=... pnpm configure:google
 */
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { dirname, resolve } from 'node:path';

const id = process.env.GOOGLE_CLIENT_ID?.trim();
const secret = process.env.GOOGLE_CLIENT_SECRET?.trim();
if (!id || !secret) {
  console.error('GOOGLE_CLIENT_ID and GOOGLE_CLIENT_SECRET are required.');
  process.exit(1);
}
const cwd = resolve(dirname(fileURLToPath(import.meta.url)), '..');
for (const [name, value] of [
  ['GOOGLE_CLIENT_ID', id],
  ['GOOGLE_CLIENT_SECRET', secret],
] as const) {
  execFileSync('npx', ['wrangler', 'secret', 'put', name], {
    cwd,
    input: value,
    stdio: ['pipe', 'inherit', 'inherit'],
  });
}
execFileSync('npx', ['wrangler', 'deploy'], {
  cwd,
  stdio: ['ignore', 'inherit', 'inherit'],
});
console.log('Google OAuth credentials applied and the cartwise Worker deployed.');
