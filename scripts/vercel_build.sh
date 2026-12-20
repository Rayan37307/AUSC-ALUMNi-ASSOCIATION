#!/bin/sh
# Build script for Vercel (Flutter web).
# Vercel limits the buildCommand field to 256 characters, so the real work
# lives here. Set SUPABASE_URL and SUPABASE_ANON_KEY in Vercel project env.
set -eu

if [ -z "${SUPABASE_URL:-}" ]; then
  echo "Missing SUPABASE_URL env var in Vercel"
  exit 1
fi
if [ -z "${SUPABASE_ANON_KEY:-}" ]; then
  echo "Missing SUPABASE_ANON_KEY env var in Vercel"
  exit 1
fi

# The app loads .env as an asset. .env is gitignored, so write it here.
printf 'SUPABASE_URL=%s\nSUPABASE_ANON_KEY=%s\n' "$SUPABASE_URL" "$SUPABASE_ANON_KEY" > .env

if [ ! -x _flutter/bin/flutter ]; then
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git _flutter
fi

_flutter/bin/flutter build web --release --no-wasm-dry-run
