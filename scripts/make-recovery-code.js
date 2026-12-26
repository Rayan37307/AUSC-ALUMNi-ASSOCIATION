// Generate a recovery code for a user and print a ready-to-run SQL INSERT
// for public.recovery_codes (salt + PBKDF2 hash only).
// Mirrors supabase/functions/recovery-code/index.ts exactly.
// Usage: node scripts/make-recovery-code.js <user_id>
// Prints the SQL INSERT; the code is also printed for the user.
'use strict';

const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const CODE_LENGTH = 12;
const ITERATIONS = 120000;

function toHex(bytes) {
  return [...bytes].map((b) => b.toString(16).padStart(2, '0')).join('');
}
function fromHex(hex) {
  const out = new Uint8Array(hex.length / 2);
  for (let i = 0; i < out.length; i++) {
    out[i] = parseInt(hex.slice(i * 2, i * 2 + 2), 16);
  }
  return out;
}
function generateCode() {
  const bytes = new Uint8Array(CODE_LENGTH);
  crypto.getRandomValues(bytes);
  let raw = '';
  for (const b of bytes) raw += ALPHABET[b & 31];
  return `${raw.slice(0, 4)}-${raw.slice(4, 8)}-${raw.slice(8, 12)}`;
}
function normalizeCode(code) {
  return (code ?? '').toUpperCase().replace(/[^A-Z0-9]/g, '');
}
async function hashCode(code, saltHex) {
  const key = await crypto.subtle.importKey(
    'raw',
    new TextEncoder().encode(normalizeCode(code)),
    'PBKDF2',
    false,
    ['deriveBits'],
  );
  const bits = await crypto.subtle.deriveBits(
    {
      name: 'PBKDF2',
      salt: fromHex(saltHex),
      iterations: ITERATIONS,
      hash: 'SHA-256',
    },
    key,
    256,
  );
  return toHex(new Uint8Array(bits));
}

async function main() {
  const userId = process.argv[2];
  if (!userId) {
    console.error('Usage: node scripts/make-recovery-code.js <user_id>');
    process.exit(1);
  }
  const salt = toHex(crypto.getRandomValues(new Uint8Array(16)));
  const code = generateCode();
  const hash = await hashCode(code, salt);
  console.log('-- Insert this into the Supabase SQL Editor (after supabase_recovery_codes.sql is run):');
  console.log(`INSERT INTO public.recovery_codes (user_id, salt, hash, attempts, locked_until, created_at, updated_at)`);
  console.log(`VALUES ('${userId}', '${salt}', '${hash}', 0, NULL, NOW(), NOW())`);
  console.log('ON CONFLICT (user_id) DO UPDATE');
  console.log('  SET salt = EXCLUDED.salt, hash = EXCLUDED.hash, attempts = 0, locked_until = NULL, updated_at = NOW();');
  console.log('-- Recovery code for this account (give to the user):');
  console.log(code);
}
main();
