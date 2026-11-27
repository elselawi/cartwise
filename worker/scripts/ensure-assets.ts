/**
 * wrangler's assets directory must exist before `wrangler dev` or tests start.
 * The real directory is produced by `flutter build web`.
 */
import { mkdirSync, writeFileSync, existsSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const dir = resolve(root, 'app/build/web');
mkdirSync(dir, { recursive: true });
const index = resolve(dir, 'index.html');
if (!existsSync(index)) {
  writeFileSync(
    index,
    '<!doctype html><html><body>Build the Flutter app to replace this placeholder.</body></html>\n',
  );
}
