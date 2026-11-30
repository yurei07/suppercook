import { createHash, randomInt } from 'node:crypto';

const CODE_TTL_MS = 24 * 60 * 60 * 1000;

export function generateCode(): string {
  return String(randomInt(100_000, 1_000_000));
}

export function hashCode(code: string): string {
  return createHash('sha256').update(code).digest('hex');
}

export function codeExpiry(): Date {
  return new Date(Date.now() + CODE_TTL_MS);
}
