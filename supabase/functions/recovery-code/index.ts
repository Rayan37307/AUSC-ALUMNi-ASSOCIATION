// Supabase Edge Function: recovery-code
//
// Free password reset with a recovery code. No SMS, no email, no paid service.
//
// Actions (POST JSON, always answers HTTP 200 with { ok, code?, error? }):
//   { action: "create", access_token }
//       Signed-in user asks for a recovery code. Creates a new random code,
//       stores only a PBKDF2 hash, and returns the code once.
//   { action: "reset", phone, code, new_password }
//       Checks the phone + code. On success sets the new password and deletes
//       the code (one-time use).
//
// Uses the service role key, which Supabase gives to Edge Functions for free.
// Turn OFF "Verify JWT" for this function: the app calls it before sign-in.

import { createClient } from 'npm:@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

// No I, O, 0 and 1, so the code is easy to read aloud or copy.
const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const CODE_LENGTH = 12;
const ITERATIONS = 120000;
const MAX_ATTEMPTS = 5;
const LOCK_MINUTES = 15;
const EMAIL_DOMAIN = 'phone.ausc-alumni.app';

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

function toHex(bytes: Uint8Array): string {
  return [...bytes].map((b) => b.toString(16).padStart(2, '0')).join('');
}

function fromHex(hex: string): Uint8Array {
  const out = new Uint8Array(hex.length / 2);
  for (let i = 0; i < out.length; i++) {
    out[i] = parseInt(hex.slice(i * 2, i * 2 + 2), 16);
  }
  return out;
}

function normalizeCode(code: string): string {
  return (code ?? '').toUpperCase().replace(/[^A-Z0-9]/g, '');
}

function generateCode(): string {
  const bytes = new Uint8Array(CODE_LENGTH);
  crypto.getRandomValues(bytes);
  let raw = '';
  for (const b of bytes) raw += ALPHABET[b & 31];
  return `${raw.slice(0, 4)}-${raw.slice(4, 8)}-${raw.slice(8, 12)}`;
}

async function hashCode(code: string, saltHex: string): Promise<string> {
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

function timingSafeEqual(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

// Same rules as the app: BD numbers become 8801XXXXXXXXX, other countries
// keep dial code + national number without a leading zero.
function canonicalPhone(raw: string): string | null {
  let d = (raw ?? '').replace(/\D/g, '');
  if (d.startsWith('00')) d = d.slice(2);
  if (/^01[3-9]\d{8}$/.test(d)) return '880' + d.slice(1);
  if (/^8801[3-9]\d{8}$/.test(d)) return d;
  if (d.length >= 7 && d.length <= 15) return d.replace(/^0+/, '');
  return null;
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (req.method !== 'POST') {
    return json({ ok: false, error: 'Method not allowed.' }, 405);
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
  const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
  if (!supabaseUrl || !serviceKey) {
    return json({ ok: false, error: 'Server is not configured.' }, 500);
  }
  const admin = createClient(supabaseUrl, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return json({ ok: false, error: 'Invalid request.' }, 400);
  }
  const action = String(body.action ?? '');

  try {
    if (action === 'create') {
      const token = String(body.access_token ?? '');
      if (!token) {
        return json({ ok: false, error: 'Sign in first to get a recovery code.' });
      }
      const { data: userData, error: userError } = await admin.auth.getUser(
        token,
      );
      const user = userData?.user;
      if (userError || !user) {
        return json({ ok: false, error: 'Your session has ended. Sign in again.' });
      }

      const code = generateCode();
      const salt = toHex(crypto.getRandomValues(new Uint8Array(16)));
      const hash = await hashCode(code, salt);
      const { error } = await admin.from('recovery_codes').upsert(
        {
          user_id: user.id,
          salt,
          hash,
          attempts: 0,
          locked_until: null,
          updated_at: new Date().toISOString(),
        },
        { onConflict: 'user_id' },
      );
      if (error) {
        console.error('recovery_codes upsert failed', error);
        if (error.code === '42P01') {
          return json({
            ok: false,
            error: 'Recovery codes are not set up yet. Please contact an admin.',
          });
        }
        return json({
          ok: false,
          error: 'Could not create a recovery code. Try again.',
        });
      }
      return json({ ok: true, code });
    }

    if (action === 'reset') {
      const phone = canonicalPhone(String(body.phone ?? ''));
      const code = normalizeCode(String(body.code ?? ''));
      const newPassword = String(body.new_password ?? '');
      if (!phone) {
        return json({ ok: false, error: 'Enter a valid mobile number.' });
      }
      if (code.length < 8) {
        return json({ ok: false, error: 'Enter the full recovery code.' });
      }
      if (newPassword.length < 6) {
        return json({
          ok: false,
          error: 'Use at least 6 characters for the new password.',
        });
      }

      const email = `${phone}@${EMAIL_DOMAIN}`;
      let targetId: string | null = null;
      for (let page = 1; page <= 20 && !targetId; page++) {
        const { data, error } = await admin.auth.admin.listUsers({
          page,
          perPage: 1000,
        });
        if (error) {
          console.error('listUsers failed', error);
          break;
        }
        const users = data?.users ?? [];
        const found = users.find(
          (u) => (u.email ?? '').toLowerCase() === email,
        );
        if (found) targetId = found.id;
        if (users.length < 1000) break;
      }
      if (!targetId) {
        return json({
          ok: false,
          error: 'No account was found with this mobile number.',
        });
      }

      const { data: row, error: rowError } = await admin
        .from('recovery_codes')
        .select('salt, hash, attempts, locked_until')
        .eq('user_id', targetId)
        .maybeSingle();
      if (rowError) {
        console.error('recovery_codes select failed', rowError);
        if (rowError.code === '42P01') {
          return json({
            ok: false,
            error: 'Recovery codes are not set up yet. Please contact an admin.',
          });
        }
        return json({
          ok: false,
          error: 'Could not check the recovery code. Try again.',
        });
      }
      if (!row) {
        return json({
          ok: false,
          error: 'No recovery code exists for this account. Contact an admin.',
        });
      }

      if (
        row.locked_until &&
        new Date(row.locked_until).getTime() > Date.now()
      ) {
        return json({
          ok: false,
          error: `Too many wrong tries. Wait ${LOCK_MINUTES} minutes and try again.`,
        });
      }

      const candidate = await hashCode(code, row.salt);
      if (!timingSafeEqual(candidate, row.hash)) {
        const attempts = (row.attempts ?? 0) + 1;
        const update: Record<string, unknown> = { attempts };
        if (attempts >= MAX_ATTEMPTS) {
          update.attempts = 0;
          update.locked_until = new Date(
            Date.now() + LOCK_MINUTES * 60 * 1000,
          ).toISOString();
        }
        await admin
          .from('recovery_codes')
          .update(update)
          .eq('user_id', targetId);
        const left = MAX_ATTEMPTS - attempts;
        return json({
          ok: false,
          error:
            left > 0
              ? `Wrong recovery code. ${left} ${left === 1 ? 'try' : 'tries'} left.`
              : `Wrong recovery code. Wait ${LOCK_MINUTES} minutes and try again.`,
        });
      }

      const { error: updateError } = await admin.auth.admin.updateUserById(
        targetId,
        { password: newPassword },
      );
      if (updateError) {
        console.error('password update failed', updateError);
        return json({
          ok: false,
          error: updateError.message || 'Could not reset the password. Try again.',
        });
      }

      // One-time code: remove it after a successful reset.
      await admin.from('recovery_codes').delete().eq('user_id', targetId);
      return json({ ok: true });
    }

    return json({ ok: false, error: 'Unknown action.' }, 400);
  } catch (e) {
    console.error('recovery-code error', e);
    return json({ ok: false, error: 'Server error. Try again in a minute.' }, 500);
  }
});
