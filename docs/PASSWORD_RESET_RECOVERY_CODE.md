# Password reset with a recovery code (free)

No SMS, no email, no AI service. It uses only Supabase free tier.

## How it works for the user

1. At sign-up, the app shows a recovery code like `K7QM-4XTP-9RWD`. The user
   saves it somewhere safe. The code shows only once.
2. The user can get a new code anytime in **Settings → Recovery code**. A new
   code replaces the old one.
3. On the Sign In screen, the user taps **Forgot password?**, then enters:
   mobile number, recovery code and a new password.
4. The password changes right away. The code then stops working (one-time use).
5. After signing in again, the user gets a new code in Settings.

## Why it is safe

- The server keeps only a PBKDF2 hash of the code, never the code itself. The
  `recovery_codes` table has row-level security on and no client access.
- 5 wrong tries lock that account's reset for 15 minutes.
- The code is random, 12 characters from 32 symbols (no `0/O/1/I`).

## One-time setup (about 5 minutes)

### 1. Make the table

Open Supabase → SQL Editor → New query, paste `supabase_recovery_codes.sql`
from the project folder, and run it.

### 2. Add the Edge Function

Open Supabase → Edge Functions → **Deploy a new function** → **Via Editor**.

- Name: `recovery-code` (must match exactly).
- Paste the content of `supabase/functions/recovery-code/index.ts`.
- Deploy.

Then open the function → Settings → turn **Verify JWT** OFF. The app calls
this function before sign-in, and the app uses a publishable key, not a JWT.

`SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY` are given to the function by
Supabase for free. No extra secrets are needed.

### 3. Rebuild the app

Rebuild the APK/AAB and redeploy on Vercel so the new screens are live.

## Check after setup

1. Sign up with a test number. The recovery code dialog must show.
2. Sign out. Tap **Forgot password?**.
3. Enter the number, the code and a new password. Sign in with the new one.
4. Try the same code again. It must fail ("No recovery code exists...").

## If something fails

| Message on screen | Cause | Fix |
| --- | --- | --- |
| Recovery codes are not set up yet | SQL not run | Run `supabase_recovery_codes.sql` |
| Could not reach the server | Function missing or Verify JWT is on | Redeploy the function, turn Verify JWT off |
| No recovery code exists for this account | Code already used or never made | Sign in, Settings → Recovery code |
| Too many wrong tries | 5 wrong codes | Wait 15 minutes |

## Note

Everyone needs an account now. Visitors who are not signed in are sent to the
Sign In screen. Use **Sign Up** to create an account first.
