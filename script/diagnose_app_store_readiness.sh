#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOCAL_APPSTORE_ENV="$ROOT_DIR/.env.appstore"
LOCAL_SIGNING_ENV="$ROOT_DIR/.env.signing"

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

APP_STORE_SIGNING_IDENTITY="${APP_STORE_SIGNING_IDENTITY:-}"
APP_STORE_INSTALLER_IDENTITY="${APP_STORE_INSTALLER_IDENTITY:-}"
APP_STORE_PROVISIONING_PROFILE="${APP_STORE_PROVISIONING_PROFILE:-}"

section() {
  printf "\n== %s ==\n" "$1"
}

section "Xcode"
xcodebuild -version
xcodebuild -list

section "Code signing identities"
security find-identity -p codesigning -v || true

section "Expected App Store identities"
if [[ -n "$APP_STORE_SIGNING_IDENTITY" ]]; then
  echo "App signing identity: $APP_STORE_SIGNING_IDENTITY"
else
  echo "Missing APP_STORE_SIGNING_IDENTITY"
fi

if [[ -n "$APP_STORE_INSTALLER_IDENTITY" ]]; then
  echo "Installer identity: $APP_STORE_INSTALLER_IDENTITY"
else
  echo "Missing APP_STORE_INSTALLER_IDENTITY"
fi

section "Provisioning profile"
if [[ -n "$APP_STORE_PROVISIONING_PROFILE" ]]; then
  if [[ -f "$APP_STORE_PROVISIONING_PROFILE" ]]; then
    echo "Found provisioning profile: $APP_STORE_PROVISIONING_PROFILE"
  else
    echo "Configured provisioning profile does not exist: $APP_STORE_PROVISIONING_PROFILE"
  fi
else
  echo "No APP_STORE_PROVISIONING_PROFILE configured"
fi

section "Local build"
swift build -c release

section "Current unsigned App Store bundle"
"$ROOT_DIR/script/package_app_store.sh"

APP_BUNDLE="$ROOT_DIR/dist/app-store/VamosAgachar.app"
PKG_PATH="$ROOT_DIR/dist/app-store/VamosAgachar.pkg"

section "Bundle inspection"
plutil -lint "$APP_BUNDLE/Contents/Info.plist"
codesign -dvvv --entitlements :- "$APP_BUNDLE" || true

if [[ -f "$PKG_PATH" ]]; then
  section "Package signature"
  pkgutil --check-signature "$PKG_PATH"
else
  section "Package signature"
  echo "No pkg generated yet. Configure APP_STORE_INSTALLER_IDENTITY."
fi
