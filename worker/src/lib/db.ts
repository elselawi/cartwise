export type SqlValue = string | number | null | ArrayBuffer | Uint8Array;

export async function all<T>(
  db: D1Database,
  sql: string,
  ...bindings: SqlValue[]
): Promise<T[]> {
  const stmt = bindings.length > 0 ? db.prepare(sql).bind(...bindings) : db.prepare(sql);
  const result = await stmt.all<T>();
  return result.results ?? [];
}

export async function first<T>(
  db: D1Database,
  sql: string,
  ...bindings: SqlValue[]
): Promise<T | null> {
  const stmt = bindings.length > 0 ? db.prepare(sql).bind(...bindings) : db.prepare(sql);
  return (await stmt.first<T>()) ?? null;
}

export async function run(
  db: D1Database,
  sql: string,
  ...bindings: SqlValue[]
): Promise<D1Result> {
  const stmt = bindings.length > 0 ? db.prepare(sql).bind(...bindings) : db.prepare(sql);
  return stmt.run();
}

export function statements(db: D1Database, list: Array<[string, SqlValue[]]>): D1PreparedStatement[] {
  return list.map(([sql, bindings]) => db.prepare(sql).bind(...bindings));
}

/** JSON-decode without throwing; returns fallback for malformed stored JSON. */
export function parseJson<T>(value: string | null | undefined, fallback: T): T {
  if (!value) return fallback;
  try {
    return JSON.parse(value) as T;
  } catch {
    return fallback;
  }
}

export function chunk<T>(items: T[], size: number): T[][] {
  if (size <= 0) throw new Error('chunk size must be positive');
  const out: T[][] = [];
  for (let i = 0; i < items.length; i += size) out.push(items.slice(i, i + size));
  return out;
}
