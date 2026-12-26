-- AUSC Alumni: group column (Science / Business Studies / Humanities).
-- Run in the Supabase SQL Editor after supabase_setup.sql (safe to run more than once).
--   https://app.supabase.com/project/mefthrvjlcwsoflvwuvj/sql/new
--
-- group: 'Science', 'Business Studies' or 'Humanities' (empty for older
-- records). batch_year is the member's batch year.

ALTER TABLE alumni ADD COLUMN IF NOT EXISTS "group" TEXT DEFAULT '';
