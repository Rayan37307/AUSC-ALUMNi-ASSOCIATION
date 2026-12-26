-- List all auth.users with their stored phone (raw_user_meta_data->>'phone')
-- and email, so you can pick the account's id.
SELECT id,
       email,
       raw_user_meta_data->>'phone' AS phone
FROM auth.users
ORDER BY email;
