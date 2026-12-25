#!/usr/bin/env bash
# Usage: build-gecko.sh <linux|windows|android>  (UNVERIFIED)
set -euo pipefail
PLATFORM="${1:?linux|windows|android}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
bash scripts/fetch-gecko.sh
bash scripts/apply-overlay.sh gecko-src "$PLATFORM"
mkdir -p "$ROOT/out"
cd gecko-src
CHOICE=browser; [ "$PLATFORM" = android ] && CHOICE=mobile_android
./mach bootstrap --no-interactive --application-choice "$CHOICE"
./mach build
case "$PLATFORM" in
  linux)
    ./mach package
    PKG="$(ls obj-hongo-linux/dist/*.tar.* | head -n1)"
    python3 "$ROOT/scripts/hongo_pack.py" "$PKG" "$ROOT/out/hongo-linux-x86_64.tar.gz" targz
    ;;
  windows)
    ./mach package
    PKG="$(ls obj-hongo-win/dist/*.zip | head -n1)"
    python3 "$ROOT/scripts/hongo_pack.py" "$PKG" "$ROOT/out/hongo-windows-x86_64.zip" zip
    ;;
  android)
    ./mach android archive-geckoview
    find . -name 'geckoview*.aar' -exec cp {} "$ROOT/out/" \;
    ;;
esac
ls -l "$ROOT/out"
