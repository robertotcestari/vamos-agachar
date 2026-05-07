#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOCAL_SIGNING_ENV="$ROOT_DIR/.env.signing"
LOCAL_APPSTORE_ENV="$ROOT_DIR/.env.appstore"
PKG_PATH="${1:-$ROOT_DIR/dist/app-store/VamosAgachar.pkg}"
PROVIDER_PUBLIC_ID="${APP_STORE_PROVIDER_PUBLIC_ID:-24e2f3ee-d98a-4594-a5b7-09a1ed631932}"

if [[ -f "$LOCAL_SIGNING_ENV" ]]; then
  set -a
  # shellcheck source=/dev/null
  source "$LOCAL_SIGNING_ENV"
  set +a
fi

if [[ -f "$LOCAL_APPSTORE_ENV" ]]; then
  set -a
  # shellcheck source=/dev/null
  source "$LOCAL_APPSTORE_ENV"
  set +a
fi

if [[ ! -f "$PKG_PATH" ]]; then
  echo "Missing package: $PKG_PATH" >&2
  exit 1
fi

if [[ -z "${APPLE_ID:-}" || -z "${APPLE_APP_SPECIFIC_PASSWORD:-}" ]]; then
  echo "Missing APPLE_ID or APPLE_APP_SPECIFIC_PASSWORD in .env.appstore/.env.signing" >&2
  exit 1
fi

xcrun altool --upload-package "$PKG_PATH" \
  -u "$APPLE_ID" \
  -p @env:APPLE_APP_SPECIFIC_PASSWORD \
  --provider-public-id "$PROVIDER_PUBLIC_ID" \
  --show-progress \
  --output-format json
