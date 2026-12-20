-- AUSC Alumni: recovery codes for free password reset
-- Run in the Supabase SQL Editor after supabase_setup.sql.
--   https://app.supabase.com/project/kufwfwzwgisxtwqvasek/sql/new
-- Safe to run more than once.
--
-- One row per user. Only the Edge Function "recovery-code" (service role)
-- reads or writes this table: row-level security is on and no client
-- policies exist, so the app can never read a hash.

CREATE TABLE IF NOT EXISTS public.recovery_codes (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  salt TEXT NOT NULL,
  hash TEXT NOT NULL,
  attempts INT NOT NULL DEFAULT 0,
  locked_until TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.recovery_codes ENABLE ROW LEVEL SECURITY;

-- No policies on purpose. Clients (anon / authenticated) get no access.
REVOKE ALL ON TABLE public.recovery_codes FROM anon, authenticated;

-- Check who has a recovery code (run as admin in the SQL Editor only):
-- SELECT rc.user_id, u.raw_user_meta_data->>'phone' AS phone,
--        u.raw_user_meta_data->>'full_name' AS name, rc.updated_at
-- FROM public.recovery_codes rc
-- JOIN auth.users u ON u.id = rc.user_id
-- ORDER BY rc.updated_at DESC;
