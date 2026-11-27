import { sha256 } from '@noble/hashes/sha2.js';
import { base32Key, sha256Hex } from '../lib/ids';

/** NFKC → lowercase → trim → collapse whitespace → strip punctuation except + - ' */
export function normalizeText(input: string): string {
  return input
    .normalize('NFKC')
    .toLowerCase()
    .trim()
    .replace(/\s+/g, ' ')
    .replace(/[^\p{L}\p{N}\s+'-]/gu, '')
    .replace(/\s+/g, ' ')
    .trim();
}

/** Remove control characters, collapse whitespace, truncate to 160 chars. */
export function sanitizeRawText(input: string): string {
  return input
    .replace(/[\u0000-\u001f\u007f]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim()
    .slice(0, 160);
}

export function canonicalKeyFor(nameEn: string): string {
  const data = new TextEncoder().encode(normalizeText(nameEn));
  return base32Key(sha256(data)).slice(0, 16);
}

export function aliasKeyFor(textWithoutQuantity: string, language: string): string {
  return sha256Hex(`${normalizeText(textWithoutQuantity)}|${language.toLowerCase()}`);
}

export function personColor(seed: string): string {
  const palette = ['#2E7D5B', '#2563EB', '#C2410C', '#7C3AED', '#0E7490', '#B91C1C', '#4D7C0F', '#A21CAF'];
  let hash = 0;
  for (let i = 0; i < seed.length; i++) hash = (hash * 31 + seed.charCodeAt(i)) >>> 0;
  return palette[hash % palette.length]!;
}
