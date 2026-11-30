// JWT secret resolution with an insecure dev-only fallback.

/**
 * Secret for signing JWTs. In dev mode without JWT_SECRET in .env
 * a fallback is used — it is only suitable for local development.
 */
const DEV_FALLBACK_SECRET = 'dev-only-insecure-secret-change-me';

export function getJwtSecret(): string {
  return process.env.JWT_SECRET ?? DEV_FALLBACK_SECRET;
}

export function isJwtSecretConfigured(): boolean {
  return Boolean(process.env.JWT_SECRET);
}
