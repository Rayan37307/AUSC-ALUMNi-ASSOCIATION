# Release Log — AUSC Alumni

This file tracks every app version, build and deploy.
Update it **before** each build. Write facts only: version, date, commit, result.

App: **AUSC Alumni** · Package: `com.ausc.alumni` · Repo: `Rayan37307/AUSC-ALUMNi-ASSOCIATION`

---

## 1. App versions

| Version | versionCode | Date | Commit | Main change | Status |
|---|---|---|---|---|---|
| 1.0.0+1 | 1 | 2026-03-22 | `cdfce42` | First working version (UI, web build) | Old |
| 1.0.0+3 | 3 | 2026-10-07 | `856f1b7` | Dark theme, logo splash, gallery, no media permissions | Old |
| 1.0.0+4 | 4 | 2026-10-07 | `98b1f76` | Account deletion page, privacy policy, play prep | Old, AAB built (61.2 MB) |
| 1.0.1+5 | 5 | 2026-12-18 | `01f795a` | Photo upload, blood group, BD address, edit screen | Not checked on Play |
| 1.0.2+6 | 6 | 2026-12-19 | `cca3384` | Better search, version text in Settings | Not checked on Play |
| 1.0.3+7 | 7 | 2026-12-20 | `672c59b` | Sign-in gate, recovery-code reset, 248 countries | **Ready to build** |
| 1.0.4+8 | 8 | 2026-12-24 | _TBD_ | Share message now includes the Google Play link | _TBD_ |
| 1.0.5+9 | 9 | 2026-12-26 | _TBD_ | Group, required Currently Doing, developer credit | _TBD_ |
| 1.0.6+10 | 10 | 2026-12-26 | _TBD_ | Group field, version gate blocking builds below 1.0.6 | _TBD_ |

Notes:
- Play rejects a versionCode that is not higher than the last uploaded one.
- Check in Play Console which versionCode is live, then update the **Status** column.
- No git tags exist yet. Push a `v1.0.3` tag after the 1.0.3 build works.

---

## 2. What changed in 1.0.6+10



- Group (Science / Business Studies / Humanities) on the add/edit form, before
  the batch year. Profiles show "Science · 2009" style labels; search matches
  group. (An earlier SSC/HSC level picker was dropped before release.)

- Version gate: on startup the app checks the `app_version` table and shows a

  blocking "Update required" screen (Google Play button) when the installed

  build is below the minimum versionCode. Default minimum is 10 (1.0.6); raise

  it in the SQL Editor only after the new build is live. The gate is soft:

  the backend keeps serving old builds, so a patched build still works.

- DB: new `public.app_version` table (see `supabase_app_version.sql`).



---



## 3. What changed in 1.0.5+9



- Add form: Group (Science / Business Studies / Humanities) before the year.

- "Currently Doing" is required on the add/edit form.

- Detail, list and home cards show "Science · 2009" style chips; search
  matches group.

- Settings > About: "About developer" tile crediting Tasin Bin Tareq / TZS Pixels,

  linking to tzspixels.com.

- DB: new `alumni.group` column (see `supabase_alumni_education.sql`).



---



## 4. What changed in 1.0.4+8

- Settings: "Share the app" message now includes a link to the AUSC Alumni Association app on Google Play.

---

## 5. What changed in 1.0.3+7

- The app needs sign-up or sign-in. All routes except `/login`, `/signup` and
  `/forgot-password` go to `/login`.
- Sign-up shows a one-time recovery code (`XXXX-XXXX-XXXX`). The server stores
  only a hash of it.
- "Forgot password?" on the Login screen: phone + recovery code + new password.
  One use only. 5 wrong tries lock the code for 15 minutes.
- Settings: "Recovery code" makes a new code. Version tile shows `1.0.3`.
- Phone picker lists 248 countries and territories.
- Release build: `--obfuscate --split-debug-info=build/symbols`. Symbols go to
  GitHub Actions artifact `app-symbols` (kept 90 days), not in the AAB.

Commits in this release:
- `672c59b` chore: prepare 1.0.3+7 Play Store release
- `536e0ac` feat: gate app behind sign-up and add free recovery-code password reset
- `d22f697` feat: show all countries in phone country picker
- `6f75232` fix: keep Vercel buildCommand under 256 characters
- `83444d1` chore: prepare web deploy on Vercel
- `d04903a` feat: add phone number input with country code picker

---

## 6. Backend and database changes

| Date | Item | Where | Done? |
|---|---|---|---|
| 2026-12-20 | `recovery_codes` table + RLS | `supabase_recovery_codes.sql` | No — run it in Supabase SQL Editor |
| 2026-12-20 | Edge Function `recovery-code` (Verify JWT **OFF**) | `supabase/functions/recovery-code/index.ts` | No — not deployed yet (gateway 404). Deploy via Dashboard |
| 2026-12-19 | Alumni ownership rules | `supabase_alumni_ownership.sql` | Earlier |
| — | Admin table | `supabase_admins.sql` | Earlier |

Setup steps: `docs/PASSWORD_RESET_RECOVERY_CODE.md`.

---

## 7. Play Console upload log

Add one row for each upload. Copy the text from the Play Console release page.

| Date | Version | versionCode | Track | AAB size | Result | Notes |
|---|---|---|---|---|---|---|
| _TBD_ | 1.0.3 | 7 | Production | _TBD_ | _Pending_ | Needs keystore and Supabase reset setup |

Checks before every upload:
- [ ] Version in `pubspec.yaml` is higher than the last upload.
- [ ] `SettingsScreen.appVersion` shows the same version.
- [ ] `flutter analyze` has 0 errors and 0 warnings.
- [ ] `android/key.properties` and the keystore exist (or GitHub secrets are set).
- [ ] New SQL and Edge Functions are deployed in Supabase.
- [ ] Privacy policy URL and delete-account URL open without login:
      `https://rayan37307.github.io/AUSC-ALUMNi-ASSOCIATION/` and
      `https://rayan37307.github.io/AUSC-ALUMNi-ASSOCIATION/delete-account.html`
- [ ] Data safety form in Play Console still matches the app.
- [ ] Test on a real phone: sign up, sign out, sign in, reset password.
- [ ] Release notes added in the console (text in `docs/PLAY_UPLOAD_CHECKLIST.md` §8).

---

## 8. Web deploy log (Vercel)

| Date | Commit | Change | Result |
|---|---|---|---|
| 2026-12-20 | `6f75232` | Build command moved to `scripts/vercel_build.sh` | Fixed length error; redeploy not confirmed |
| 2026-12-20 | `83444d1` | First Vercel setup | Failed: `.env` missing in build |

Setup steps: `docs/WEB_DEPLOY_VERCEL.md`.

---

## 9. Template for the next release

1. Copy the last row in section 1 and raise the number: `1.0.6+10`.
2. Change `pubspec.yaml` version and `SettingsScreen.appVersion`.
3. Add a "What changed" section here.
4. Run the checks in section 4.
5. Commit, push, build, upload.
6. Fill in the Play Console upload log row and the **Status** in section 1.
7. Push tag `v1.0.6`.
