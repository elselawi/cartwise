type Level = 'debug' | 'info' | 'warn' | 'error';

const REDACTIONS: Array<[RegExp, string]> = [
  [/sk-or-[A-Za-z0-9_-]+/g, 'sk-or-REDACTED'],
  [/(authorization"\s*:\s*")[^"]+/gi, '$1REDACTED'],
  [/(apiKey"\s*:\s*")[^"]+/gi, '$1REDACTED'],
  [/\bBearer\s+[A-Za-z0-9._~+/-]+=*/g, 'Bearer REDACTED'],
];

export function redact(value: string): string {
  let out = value;
  for (const [re, replacement] of REDACTIONS) out = out.replace(re, replacement);
  return out;
}

function redactObject(value: unknown, depth = 0): unknown {
  if (depth > 4) return '[deep]';
  if (typeof value === 'string') return redact(value);
  if (Array.isArray(value)) return value.map((v) => redactObject(v, depth + 1));
  if (value && typeof value === 'object') {
    const out: Record<string, unknown> = {};
    for (const [k, v] of Object.entries(value as Record<string, unknown>)) {
      if (/authorization|apikey|api_key|password|token|secret/i.test(k)) out[k] = 'REDACTED';
      else out[k] = redactObject(v, depth + 1);
    }
    return out;
  }
  return value;
}

export interface LogContext {
  requestId?: string;
  houseId?: string;
  userId?: string;
  route?: string;
}

export function log(level: Level, event: string, data: Record<string, unknown> = {}): void {
  const line = JSON.stringify({
    level,
    event,
    at: new Date().toISOString(),
    ...(redactObject(data) as Record<string, unknown>),
  });
  if (level === 'error') console.error(line);
  else if (level === 'warn') console.warn(line);
  else console.log(line);
}

export const logger = {
  debug: (event: string, data?: Record<string, unknown>) => log('debug', event, data),
  info: (event: string, data?: Record<string, unknown>) => log('info', event, data),
  warn: (event: string, data?: Record<string, unknown>) => log('warn', event, data),
  error: (event: string, data?: Record<string, unknown>) => log('error', event, data),
};
