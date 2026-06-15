#!/usr/bin/env bash
# Publish the demo .dmg to Vercel Blob at a stable public URL.
#
# Usage:
#   ./scripts/publish-demo.sh            # upload the existing build/admaxxing.dmg
#   ./scripts/publish-demo.sh --build    # rebuild with package.sh first, then upload
#
# Requires the Vercel CLI. The Blob write token is read from
# $BLOB_READ_WRITE_TOKEN, or (fallback) from the sibling landing repo's
# gitignored ../admaxxing-landing/.env.local.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

DMG="build/admaxxing.dmg"
PATHNAME="admaxxing.dmg"
STABLE_URL="https://s8k87examtfe29vq.public.blob.vercel-storage.com/${PATHNAME}"

# Optional rebuild (also builds automatically if the .dmg is missing).
if [[ "${1:-}" == "--build" || ! -f "$DMG" ]]; then
  echo "▶ Building ${DMG} …"
  ./scripts/package.sh
fi

if [[ ! -f "$DMG" ]]; then
  echo "✗ ${DMG} not found. Run ./scripts/package.sh first." >&2
  exit 1
fi

# Resolve the Blob write token.
TOKEN="${BLOB_READ_WRITE_TOKEN:-}"
if [[ -z "$TOKEN" ]]; then
  ENV_FILE="../admaxxing-landing/.env.local"
  if [[ -f "$ENV_FILE" ]]; then
    TOKEN="$(grep -E '^BLOB_READ_WRITE_TOKEN=' "$ENV_FILE" | head -1 | cut -d= -f2- | tr -d '"')"
  fi
fi
if [[ -z "$TOKEN" ]]; then
  echo "✗ No BLOB_READ_WRITE_TOKEN found." >&2
  echo "  Export it, or add it to ../admaxxing-landing/.env.local." >&2
  echo "  Get it from: Vercel → admaxxing-landing → Storage → admaxxing-dl." >&2
  exit 1
fi

echo "▶ Uploading ${DMG} → ${PATHNAME} …"
vercel blob put "$DMG" \
  --pathname "$PATHNAME" \
  --force true \
  --rw-token "$TOKEN"

echo "✓ Done. Stable URL: ${STABLE_URL}"
