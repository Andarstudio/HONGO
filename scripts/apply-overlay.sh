#!/usr/bin/env bash
# Usage: apply-overlay.sh <gecko-src> <linux|windows|android>  (UNVERIFIED)
set -euo pipefail
SRC="${1:?gecko source dir}"; PLATFORM="${2:?platform}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$(cd "$SRC" && pwd)"

# mozconfig = shared + platform
cat "$ROOT/platforms/common.mozconfig" "$ROOT/platforms/$PLATFORM/mozconfig" > "$SRC/mozconfig"

if [ "$PLATFORM" != "android" ]; then
  B="$SRC/browser/branding"
  test -d "$B/unofficial"
  rm -rf "$B/hongo" && cp -r "$B/unofficial" "$B/hongo"
  # NOTE: icons/logos are still the upstream unofficial ones until replaced.
  sed -i 's/^MOZ_APP_DISPLAYNAME=.*/MOZ_APP_DISPLAYNAME=HONGO/' "$B/hongo/configure.sh"
  for f in "$B/hongo/locales/en-US/brand.ftl" "$B/hongo/locales/en-US/brand.properties"; do
    [ -f "$f" ] && sed -i 's/Nightly/HONGO/g; s/Firefox/HONGO/g' "$f"
  done
  cat "$ROOT/overlay/hongo.js" >> "$SRC/browser/app/profile/firefox.js"
fi

shopt -s nullglob
for p in "$ROOT"/platforms/gecko/patches/*.patch; do
  echo "applying $p"; (cd "$SRC" && patch -p1 < "$p")
done
