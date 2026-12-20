# Deploy the web app on Vercel

The repo already contains `vercel.json`. Vercel builds the Flutter web app
(`flutter build web --release`) and serves `build/web`.

## 1. Import the repo

1. Go to <https://vercel.com/new> and sign in with GitHub.
2. Pick the `AUSC-ALUMNi-ASSOCIATION` repo.
3. Framework preset: **Other** (keep it).
4. Do not change the build settings. `vercel.json` sets them. The build
   command is `sh scripts/vercel_build.sh` (scripts/vercel_build.sh). Vercel
   rejects a `buildCommand` longer than 256 characters.

## 2. Add environment variables

In the Vercel project: **Settings > Environment Variables**. Add for
Production (and Preview if you want):

| Name | Value |
|---|---|
| `SUPABASE_URL` | same value as in your local `.env` |
| `SUPABASE_ANON_KEY` | same value as in your local `.env` |

The build writes these two values into `.env` before `flutter build web`,
so the `.env` file stays out of git.

## 3. Deploy

Click **Deploy**. The first build downloads the Flutter SDK, so it takes
about 5–10 minutes. Later builds reuse the cached SDK and are faster.

## 4. Allow the web address in Supabase

In Supabase: **Authentication > URL Configuration**

- **Site URL**: `https://<your-project>.vercel.app`
- **Redirect URLs**: add `https://<your-project>.vercel.app/**`

Also keep **Confirm email** turned off for phone sign-up. On a custom
domain, add the custom domain to the same list.

## 5. Check after deploy

- The page title shows **AUSC Alumni Association**.
- Alumni list loads (means `SUPABASE_URL` and key are correct).
- Open `/alumni` and press refresh: the page must load, not show 404.
- Sign up / sign in with a phone number works.
- Teachers tab loads (uses the `/ausc-api` rewrite).

## Notes

- The app is fixed to a 600 px phone-width column on wide screens
  (`lib/main.dart`), so it looks like a phone app on desktop too.
- Each deploy creates a new service worker. If a browser shows the old
  version, do a hard refresh once.
- To redeploy: push to `main`, or run `vercel --prod` after
  `npm i -g vercel`.
- Optional: add your own domain in **Settings > Domains**.
