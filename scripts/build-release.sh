#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="$ROOT/Usagress/Usagress.xcodeproj"
SCHEME="Usagress"
CONFIGURATION="Release"
DERIVED="$ROOT/build/DerivedData"
DIST="$ROOT/dist"

raw_version="${VERSION:-}"
if [[ -z "$raw_version" ]]; then
  raw_version="$(git -C "$ROOT" describe --tags --always --dirty 2>/dev/null || true)"
fi
if [[ -z "$raw_version" ]]; then
  raw_version="1.0.0"
fi
# Normalize: v1.2.3 -> 1.2.3 for filenames; keep tag-friendly slug.
VERSION_SLUG="${raw_version#v}"
VERSION_SLUG="${VERSION_SLUG//\//-}"

echo "==> Building Usagress ${VERSION_SLUG} (${CONFIGURATION})"
rm -rf "$DERIVED" "$DIST"
mkdir -p "$DIST"

xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -derivedDataPath "$DERIVED" \
  -destination "platform=macOS" \
  CODE_SIGN_IDENTITY="-" \
  CODE_SIGNING_REQUIRED=NO \
  build

APP="$DERIVED/Build/Products/${CONFIGURATION}/Usagress.app"
if [[ ! -d "$APP" ]]; then
  echo "error: built app not found at $APP" >&2
  exit 1
fi

cp -R "$APP" "$DIST/Usagress.app"

ZIP_PATH="$DIST/Usagress-${VERSION_SLUG}.zip"
DMG_PATH="$DIST/Usagress-${VERSION_SLUG}.dmg"

echo "==> Creating ZIP"
ditto -c -k --keepParent "$DIST/Usagress.app" "$ZIP_PATH"

echo "==> Creating DMG"
STAGE="$(mktemp -d "${TMPDIR:-/tmp}/usagress-dmg.XXXXXX")"
cleanup() {
  rm -rf "$STAGE"
}
trap cleanup EXIT

cp -R "$DIST/Usagress.app" "$STAGE/Usagress.app"
ln -s /Applications "$STAGE/Applications"

hdiutil create \
  -volname "Usagress" \
  -srcfolder "$STAGE" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

echo "==> Done"
echo "App: $DIST/Usagress.app"
echo "ZIP: $ZIP_PATH"
echo "DMG: $DMG_PATH"
echo
echo "Note: this build is ad-hoc signed (no Apple Developer ID / notarization)."
echo "First launch may be blocked by Gatekeeper — see README."
