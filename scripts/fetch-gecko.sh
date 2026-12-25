#!/usr/bin/env bash
# Download pinned Firefox ESR source and verify it against Mozilla's SHA256SUMS.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
VER="$(tr -d '[:space:]' < platforms/gecko/GECKO_VERSION)"
BASE="https://archive.mozilla.org/pub/firefox/releases/${VER}"
FILE="firefox-${VER}.source.tar.xz"
if [ -d gecko-src ]; then echo "gecko-src exists; skipping fetch"; exit 0; fi
curl -fL --retry 3 -o "$FILE" "${BASE}/source/${FILE}"
curl -fL --retry 3 -o SHA256SUMS "${BASE}/SHA256SUMS"
EXPECTED="$(grep " source/${FILE}\$" SHA256SUMS | cut -d' ' -f1)"
test -n "$EXPECTED" || { echo "no checksum entry for $FILE"; exit 1; }
echo "${EXPECTED}  ${FILE}" | sha256sum -c -
mkdir gecko-src
tar -xf "$FILE" -C gecko-src --strip-components=1
rm -f "$FILE"
