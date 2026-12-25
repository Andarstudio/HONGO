#!/usr/bin/env bash
# Usage: apply-overlay.sh <gecko-src> <linux|windows|android>  (UNVERIFIED)
set -euo pipefail
shopt -s nullglob
SRC="${1:?gecko source dir}"; PLATFORM="${2:?platform}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$(cd "$SRC" && pwd)"

# mozconfig = shared + platform
cat "$ROOT/platforms/common.mozconfig" "$ROOT/platforms/$PLATFORM/mozconfig" > "$SRC/mozconfig"

if [ "$PLATFORM" != "android" ]; then
  B="$SRC/browser/branding"
  test -d "$B/unofficial"
  rm -rf "$B/hongo" && cp -r "$B/unofficial" "$B/hongo"
  sed -i 's/^MOZ_APP_DISPLAYNAME=.*/MOZ_APP_DISPLAYNAME=HONGO/' "$B/hongo/configure.sh"
  for f in "$B/hongo/locales/en-US/brand.ftl" "$B/hongo/locales/en-US/brand.properties"; do
    if [ -f "$f" ]; then sed -i 's/Nightly/HONGO/g; s/Firefox/HONGO/g' "$f"; fi
  done

  # Big "H" icons (needs Pillow)
  python3 -m pip install --quiet pillow 2>/dev/null || python3 -m pip install --quiet --break-system-packages pillow
  ICONS="$(mktemp -d)"
  python3 "$ROOT/scripts/make-icons.py" --out "$ICONS"
  for f in "$B"/hongo/default*.png; do
    n="$(basename "$f" .png)"; n="${n#default}"
    if [ -f "$ICONS/icon-$n.png" ]; then cp "$ICONS/icon-$n.png" "$f"; fi
  done
  for f in "$B"/hongo/*.ico; do cp "$ICONS/hongo.ico" "$f"; done
  for pair in "about-logo.png:icon-256.png" "about-logo@2x.png:icon-512.png"; do
    dst="$B/hongo/content/${pair%%:*}"
    if [ -f "$dst" ]; then cp "$ICONS/${pair##*:}" "$dst"; fi
  done
  if [ -f "$B/hongo/content/about-logo.svg" ]; then cp "$ROOT/branding/logo.svg" "$B/hongo/content/about-logo.svg"; fi

  cat "$ROOT/overlay/hongo.js" >> "$SRC/browser/app/profile/firefox.js"
fi

for p in "$ROOT"/platforms/gecko/patches/*.patch; do
  echo "applying $p"; (cd "$SRC" && patch -p1 < "$p")
done
