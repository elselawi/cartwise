/**
 * Imports GeoNames cities15000 into D1 (CC-BY 4.0, https://www.geonames.org/).
 * Usage: tsx scripts/seed-geo.ts [--remote] [--countries=IQ,AE] [--limit=20000]
 * Requires `unzip` on PATH.
 */
import { execFileSync } from 'node:child_process';
import { createWriteStream, mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { Readable } from 'node:stream';
import { pipeline } from 'node:stream/promises';

const remote = process.argv.includes('--remote');
const countriesArg = process.argv.find((a) => a.startsWith('--countries='));
const limitArg = process.argv.find((a) => a.startsWith('--limit='));
const countries = countriesArg ? new Set(countriesArg.split('=')[1]!.toUpperCase().split(',')) : null;
const limit = limitArg ? Number(limitArg.split('=')[1]) : Infinity;

const q = (value: string) => `'${value.replace(/'/g, "''")}'`;

async function main() {
  const dir = mkdtempSync(join(tmpdir(), 'cartwise-geo-'));
  const zip = join(dir, 'cities15000.zip');
  console.log('Downloading cities15000.zip…');
  const response = await fetch('https://download.geonames.org/export/dump/cities15000.zip');
  if (!response.ok || !response.body) throw new Error(`Download failed: ${response.status}`);
  await pipeline(Readable.fromWeb(response.body as never), createWriteStream(zip));
  const txt = execFileSync('unzip', ['-p', zip, 'cities15000.txt'], { maxBuffer: 1024 * 1024 * 512 }).toString('utf8');

  const statements: string[] = [];
  let count = 0;
  for (const line of txt.split('\n')) {
    if (!line) continue;
    const p = line.split('\t');
    const geonameId = Number(p[0]);
    const name = p[1] ?? '';
    const ascii = p[2] ?? '';
    const lat = Number(p[4]);
    const lon = Number(p[5]);
    const country = p[8] ?? '';
    const admin1 = p[10] || null;
    const population = Number(p[14] ?? 0);
    const timezone = p[17] || null;
    if (!geonameId || !name || !country) continue;
    if (countries && !countries.has(country)) continue;
    statements.push(
      `INSERT OR REPLACE INTO cities (geoname_id,name,ascii_name,country_iso2,admin1,lat,lon,timezone,population) VALUES (${geonameId},${q(name)},${q(ascii)},${q(country)},${admin1 ? q(admin1) : 'NULL'},${Number.isFinite(lat) ? lat : 'NULL'},${Number.isFinite(lon) ? lon : 'NULL'},${timezone ? q(timezone) : 'NULL'},${Number.isFinite(population) ? population : 0});`,
    );
    count++;
    if (count % 5000 === 0) console.log(`prepared ${count} cities…`);
    if (count >= limit) break;
  }
  statements.push('DELETE FROM cities_fts;');
  statements.push(
    'INSERT INTO cities_fts (name, ascii_name, country_iso2, geoname_id) SELECT name, ascii_name, country_iso2, geoname_id FROM cities;',
  );

  const chunkSize = 4000;
  for (let i = 0; i < statements.length; i += chunkSize) {
    const file = join(dir, `geo-${i / chunkSize}.sql`);
    writeFileSync(file, statements.slice(i, i + chunkSize).join('\n'));
    execFileSync(
      'pnpm',
      ['exec', 'wrangler', 'd1', 'execute', 'DB', remote ? '--remote' : '--local', `--file=${file}`, '-y'],
      { stdio: 'inherit', cwd: join(import.meta.dirname, '..') },
    );
  }
  console.log(`Imported ${count} cities${countries ? ` for ${[...countries].join(',')}` : ''}.`);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
