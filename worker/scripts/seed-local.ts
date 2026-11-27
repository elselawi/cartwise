/**
 * Seeds a local (or remote) D1 database with 50 cities and a demo house.
 * Usage: pnpm --filter worker seed:local [--remote]
 * Demo sign-in: owner@cartwise.test / cartwise-demo
 */
import { execFileSync } from 'node:child_process';
import { mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { hashPassword } from '../src/lib/crypto';
import { inviteHash } from '../src/lib/ids';
import { DEFAULT_SECTION_ORDER } from '../src/domain/aisles.g';

const remote = process.argv.includes('--remote');
const pepper = process.env.JOIN_PEPPER ?? 'local-development-join-pepper-32-bytes';

const cities: Array<[number, string, string, string, string, number, number, string, number]> = [
  [98182, 'Baghdad', 'Baghdad', 'IQ', 'Baghdad', 33.3406, 44.4009, 'Asia/Baghdad', 7216000],
  [292223, 'Dubai', 'Dubai', 'AE', 'Dubai', 25.2582, 55.3047, 'Asia/Dubai', 3478300],
  [108410, 'Riyadh', 'Riyadh', 'SA', 'Riyadh', 24.6877, 46.7219, 'Asia/Riyadh', 4205961],
  [360630, 'Cairo', 'Cairo', 'EG', 'Cairo', 30.0626, 31.2497, 'Africa/Cairo', 7734614],
  [2643743, 'London', 'London', 'GB', 'England', 51.5085, -0.1257, 'Europe/London', 7556900],
  [2950159, 'Berlin', 'Berlin', 'DE', 'Berlin', 52.5244, 13.4105, 'Europe/Berlin', 3426354],
  [2988507, 'Paris', 'Paris', 'FR', 'Île-de-France', 48.8534, 2.3488, 'Europe/Paris', 2138551],
  [3117735, 'Madrid', 'Madrid', 'ES', 'Madrid', 40.4165, -3.7026, 'Europe/Madrid', 3255944],
  [3169070, 'Rome', 'Rome', 'IT', 'Lazio', 41.8919, 12.5113, 'Europe/Rome', 2318895],
  [745044, 'Istanbul', 'Istanbul', 'TR', 'Istanbul', 41.0138, 28.9497, 'Europe/Istanbul', 14804116],
  [250441, 'Amman', 'Amman', 'JO', 'Amman', 31.9552, 35.9450, 'Asia/Amman', 1275857],
  [285787, 'Kuwait City', 'Kuwait City', 'KW', 'Al Asimah', 29.3697, 47.9783, 'Asia/Kuwait', 600000],
  [290030, 'Doha', 'Doha', 'QA', 'Baladiyat ad Dawhah', 25.2867, 51.5333, 'Asia/Qatar', 344939],
  [292968, 'Abu Dhabi', 'Abu Dhabi', 'AE', 'Abu Dhabi', 24.4667, 54.3667, 'Asia/Dubai', 603492],
  [287286, 'Muscat', 'Muscat', 'OM', 'Muscat', 23.5841, 58.4078, 'Asia/Muscat', 797000],
  [2553604, 'Casablanca', 'Casablanca', 'MA', 'Casablanca-Settat', 33.5883, -7.6114, 'Africa/Casablanca', 3144909],
  [2464470, 'Tunis', 'Tunis', 'TN', 'Tunis', 36.8190, 10.1658, 'Africa/Tunis', 693210],
  [2507480, 'Algiers', 'Algiers', 'DZ', 'Alger', 36.7323, 3.0875, 'Africa/Algiers', 1977663],
  [379252, 'Khartoum', 'Khartoum', 'SD', 'Khartoum', 15.5518, 32.5324, 'Africa/Khartoum', 1974647],
  [184745, 'Nairobi', 'Nairobi', 'KE', 'Nairobi', -1.2833, 36.8167, 'Africa/Nairobi', 2750547],
  [2332459, 'Lagos', 'Lagos', 'NG', 'Lagos', 6.4541, 3.3947, 'Africa/Lagos', 8048430],
  [993800, 'Johannesburg', 'Johannesburg', 'ZA', 'Gauteng', -26.2023, 28.0436, 'Africa/Johannesburg', 2026469],
  [5128581, 'New York', 'New York', 'US', 'New York', 40.7143, -74.0060, 'America/New_York', 8175133],
  [5368361, 'Los Angeles', 'Los Angeles', 'US', 'California', 34.0522, -118.2437, 'America/Los_Angeles', 3971883],
  [6167865, 'Toronto', 'Toronto', 'CA', 'Ontario', 43.7001, -79.4163, 'America/Toronto', 2600000],
  [6173331, 'Vancouver', 'Vancouver', 'CA', 'British Columbia', 49.2497, -123.1193, 'America/Vancouver', 600000],
  [3530597, 'Mexico City', 'Mexico City', 'MX', 'Mexico City', 19.4285, -99.1277, 'America/Mexico_City', 12294193],
  [3448439, 'São Paulo', 'Sao Paulo', 'BR', 'São Paulo', -23.5475, -46.6361, 'America/Sao_Paulo', 10021295],
  [3435910, 'Buenos Aires', 'Buenos Aires', 'AR', 'Buenos Aires', -34.6132, -58.3772, 'America/Argentina/Buenos_Aires', 13076300],
  [3871336, 'Santiago', 'Santiago', 'CL', 'Santiago Metropolitan', -33.4569, -70.6483, 'America/Santiago', 4837295],
  [3936456, 'Lima', 'Lima', 'PE', 'Lima', -12.0432, -77.0282, 'America/Lima', 7737002],
  [3688689, 'Bogotá', 'Bogota', 'CO', 'Bogotá', 4.6097, -74.0817, 'America/Bogota', 7674366],
  [2147714, 'Sydney', 'Sydney', 'AU', 'New South Wales', -33.8679, 151.2073, 'Australia/Sydney', 4627345],
  [2158177, 'Melbourne', 'Melbourne', 'AU', 'Victoria', -37.8140, 144.9633, 'Australia/Melbourne', 4246375],
  [2193733, 'Auckland', 'Auckland', 'NZ', 'Auckland', -36.8485, 174.7635, 'Pacific/Auckland', 417910],
  [1850147, 'Tokyo', 'Tokyo', 'JP', 'Tokyo', 35.6895, 139.6917, 'Asia/Tokyo', 8336599],
  [1835848, 'Seoul', 'Seoul', 'KR', 'Seoul', 37.5660, 126.9784, 'Asia/Seoul', 10349312],
  [1880252, 'Singapore', 'Singapore', 'SG', 'Singapore', 1.2897, 103.8501, 'Asia/Singapore', 3547809],
  [1735161, 'Kuala Lumpur', 'Kuala Lumpur', 'MY', 'Kuala Lumpur', 3.1412, 101.6865, 'Asia/Kuala_Lumpur', 1453975],
  [1609350, 'Bangkok', 'Bangkok', 'TH', 'Bangkok', 13.7539, 100.5014, 'Asia/Bangkok', 5104476],
  [1642911, 'Jakarta', 'Jakarta', 'ID', 'Jakarta', -6.2146, 106.8451, 'Asia/Jakarta', 8540121],
  [1701668, 'Manila', 'Manila', 'PH', 'Metro Manila', 14.6042, 120.9822, 'Asia/Manila', 1600000],
  [1275339, 'Mumbai', 'Mumbai', 'IN', 'Maharashtra', 19.0728, 72.8826, 'Asia/Kolkata', 12691836],
  [1273294, 'Delhi', 'Delhi', 'IN', 'Delhi', 28.6519, 77.2315, 'Asia/Kolkata', 10927986],
  [1174872, 'Karachi', 'Karachi', 'PK', 'Sindh', 24.8608, 67.0104, 'Asia/Karachi', 11624219],
  [1185241, 'Dhaka', 'Dhaka', 'BD', 'Dhaka', 23.7104, 90.4074, 'Asia/Dhaka', 10356500],
  [1816670, 'Beijing', 'Beijing', 'CN', 'Beijing', 39.9075, 116.3972, 'Asia/Shanghai', 11716620],
  [1796236, 'Shanghai', 'Shanghai', 'CN', 'Shanghai', 31.2222, 121.4581, 'Asia/Shanghai', 22315474],
  [1819729, 'Hong Kong', 'Hong Kong', 'HK', 'Hong Kong', 22.2783, 114.1747, 'Asia/Hong_Kong', 7482500],
  [1838524, 'Taipei', 'Taipei', 'TW', 'Taipei', 25.0478, 121.5319, 'Asia/Taipei', 7871900],
];

const q = (value: string) => `'${value.replace(/'/g, "''")}'`;

async function main() {
  const now = Date.now();
  const ownerId = '01J9DEM0000000000000000001';
  const memberId = '01J9DEM0000000000000000002';
  const houseId = '01J9DEM0000000000000000003';
  const listId = '01J9DEM0000000000000000004';
  const storeId = '01J9DEM0000000000000000005';
  const ownerHash = await hashPassword('cartwise-demo');
  const memberHash = await hashPassword('cartwise-demo');
  const formatted = 'DEMO-DEMO';
  const codeHash = inviteHash(pepper, formatted);

  const statements: string[] = ['PRAGMA foreign_keys = ON;'];
  for (const c of cities) {
    statements.push(
      `INSERT OR REPLACE INTO cities (geoname_id,name,ascii_name,country_iso2,admin1,lat,lon,timezone,population) VALUES (${c[0]},${q(c[1])},${q(c[2])},${q(c[3])},${q(c[4])},${c[5]},${c[6]},${q(c[7])},${c[8]});`,
    );
  }
  statements.push(`DELETE FROM cities_fts;`);
  statements.push(
    `INSERT INTO cities_fts (name, ascii_name, country_iso2, geoname_id) SELECT name, ascii_name, country_iso2, geoname_id FROM cities;`,
  );
  statements.push(
    `INSERT OR IGNORE INTO users (id,email,email_verified_at,password_hash,display_name,color,locale,created_at) VALUES
      (${q(ownerId)},'owner@cartwise.test',${now},${q(ownerHash)},'Sam','#2E7D5B','en',${now}),
      (${q(memberId)},'member@cartwise.test',${now},${q(memberHash)},'Lina','#2563EB','en',${now});`,
  );
  const ownerRef = `(SELECT id FROM users WHERE email='owner@cartwise.test')`;
  const memberRef = `(SELECT id FROM users WHERE email='member@cartwise.test')`;
  statements.push(
    `INSERT OR IGNORE INTO houses (id,name,owner_id,country_code,city_geoname_id,city_name,currency,currency_exp,language,timezone,profile_json,diet_json,settings_json,ai_budget_usd_micros,ai_state,seq,clocks,created_at,updated_at,last_active_at)
     VALUES (${q(houseId)},'Demo House',${ownerRef},'IQ',98182,'Baghdad','IQD',3,'en','Asia/Baghdad',
       '{"adults":2,"children":1,"babies":0,"pets":0}','["halal"]','{"photos":true,"prices":true,"altHints":true,"aiAutocomplete":true,"tripBudgetMinor":25000000}',3000000,'no_key',3,'{}',${now},${now},${now});`,
  );
  statements.push(
    `INSERT OR IGNORE INTO house_members (house_id,user_id,role,joined_at,seq,clocks) VALUES
      (${q(houseId)},${ownerRef},'owner',${now},1,'{}'),
      (${q(houseId)},${memberRef},'member',${now},2,'{}');`,
  );
  statements.push(
    `INSERT OR IGNORE INTO lists (id,house_id,name,emoji,sort,clocks,seq,created_at,updated_at) VALUES
      (${q(listId)},${q(houseId)},'Groceries','🛒',0,'{}',3,${now},${now});`,
  );
  const defaultOrder = q(JSON.stringify([...DEFAULT_SECTION_ORDER]));
  statements.push(
    `INSERT OR IGNORE INTO stores (id,house_id,name,section_order,clocks,seq,created_at,updated_at) VALUES
      (${q(storeId)},${q(houseId)},'My supermarket',${defaultOrder},'{}',4,${now},${now});`,
  );
  statements.push(
    `UPDATE stores SET section_order=${defaultOrder} WHERE id=${q(storeId)} AND section_order='[]';`,
  );
  statements.push(
    `INSERT OR IGNORE INTO house_invites (code_hash,house_id,created_by,expires_at,max_uses,uses,created_at)
     VALUES (${q(codeHash)},${q(houseId)},${ownerRef},${now + 7 * 86400000},10,0,${now});`,
  );

  const dir = mkdtempSync(join(tmpdir(), 'cartwise-seed-'));
  const file = join(dir, 'seed-local.sql');
  writeFileSync(file, statements.join('\n'));
  execFileSync(
    'pnpm',
    ['exec', 'wrangler', 'd1', 'execute', 'DB', remote ? '--remote' : '--local', `--file=${file}`, '-y'],
    { stdio: 'inherit', cwd: join(import.meta.dirname, '..') },
  );
  console.log(`\nDemo sign-in: owner@cartwise.test / cartwise-demo`);
  console.log(`Invite code: ${formatted}\n`);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
