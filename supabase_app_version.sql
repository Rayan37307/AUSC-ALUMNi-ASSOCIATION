-- AUSC Alumni: minimum supported app version.
-- Run in the Supabase SQL Editor after supabase_setup.sql.
--   https://app.supabase.com/project/mefthrvjlcwsoflvwuj/sql/new
-- Safe to run more than once.
--
-- The app reads min_version_code on startup and blocks builds below it with
-- an "Update required" screen. Raise it only after the new version is live
-- on Google Play. The value is only a floor: the app also blocks builds
-- below its baked-in minimum, so lowering this row alone does not unblock.
-- Editing this row only affects builds that ship the version gate
-- (1.0.6+10 and later); older builds ignore it.

CREATE TABLE IF NOT EXISTS public.app_version (
  id BOOLEAN PRIMARY KEY DEFAULT TRUE,
  min_version_code INT NOT NULL DEFAULT 10,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.app_version ENABLE ROW LEVEL SECURITY;

-- The app reads this table without a login, so public read is enough.
-- Writes are restricted to admins: the app never writes.
DROP POLICY IF EXISTS "Anyone can read app version" ON public.app_version;
CREATE POLICY "Anyone can read app version" ON public.app_version
  FOR SELECT USING (true);

-- One row, id always true.
INSERT INTO public.app_version (id, min_version_code)
VALUES (true, 10)
ON CONFLICT (id) DO NOTHING;

-- To retire older builds, raise the floor (e.g. after 1.0.7 is live):
--   UPDATE public.app_version SET min_version_code = 11, updated_at = NOW()
--     WHERE id = true;
