-- Find the auth.users id for a phone (stored as raw_user_meta_data->>'phone').
-- Usage: replace '8801600268111' with the account's canonical phone.
SELECT id, email, raw_user_meta_data->>'phone' AS phone
FROM auth.users
WHERE raw_user_meta_data->>'phone' = '8801600268111';
