-- AUSC Alumni: highest exam + group columns.
-- Run in the Supabase SQL Editor after supabase_setup.sql (safe to run more than once).
--   https://app.supabase.com/project/mefthrvjlcwsoflvwuvj/sql/new
--
-- exam_level: 'SSC' or 'HSC' (empty for older records).
-- group: 'Science', 'Business Studies' or 'Humanities'.
-- batch_year now means the exam year for that level.

ALTER TABLE alumni ADD COLUMN IF NOT EXISTS exam_level TEXT DEFAULT '';
ALTER TABLE alumni ADD COLUMN IF NOT EXISTS "group" TEXT DEFAULT '';
