#!/usr/bin/env bash
# Copies your app icons from assets/app_icon/ into Android, Web, and login assets.
#
# Place your PNG files here (exact names):
#   icon_512.png  (512×512)
#   icon_192.png  (192×192)
#   icon_144.png  (144×144)
#   icon_96.png   (96×96)
#   icon_72.png   (72×72)
#
# Then run from project root:
#   chmod +x scripts/setup_app_icons.sh
#   ./scripts/setup_app_icons.sh

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/assets/app_icon"
ANDROID_RES="$ROOT/android/app/src/main/res"

require() {
  if [[ ! -f "$1" ]]; then
    echo "Missing: $1"
    echo "Add your icon PNGs to assets/app_icon/ (see script header)."
    exit 1
  fi
}

require "$SRC/icon_512.png"
require "$SRC/icon_192.png"
require "$SRC/icon_144.png"
require "$SRC/icon_96.png"
require "$SRC/icon_72.png"

echo "→ Android launcher icons"
cp "$SRC/icon_72.png"  "$ANDROID_RES/mipmap-hdpi/ic_launcher.png"
cp "$SRC/icon_96.png"  "$ANDROID_RES/mipmap-xhdpi/ic_launcher.png"
cp "$SRC/icon_144.png" "$ANDROID_RES/mipmap-xxhdpi/ic_launcher.png"
cp "$SRC/icon_192.png" "$ANDROID_RES/mipmap-xxxhdpi/ic_launcher.png"
# mdpi = 48×48 (scale down from 72)
sips -z 48 48 "$SRC/icon_72.png" --out "$ANDROID_RES/mipmap-mdpi/ic_launcher.png" >/dev/null

echo "→ Chrome / Web"
cp "$SRC/icon_512.png" "$ROOT/web/icons/Icon-512.png"
cp "$SRC/icon_512.png" "$ROOT/web/icons/Icon-maskable-512.png"
cp "$SRC/icon_192.png" "$ROOT/web/icons/Icon-192.png"
cp "$SRC/icon_192.png" "$ROOT/web/icons/Icon-maskable-192.png"
# Tab favicon (32×32)
sips -z 32 32 "$SRC/icon_192.png" --out "$ROOT/web/favicon.png" >/dev/null

echo "→ Login page logo"
cp "$SRC/icon_192.png" "$ROOT/assets/headhunter_logo.png"

echo "Done. Restart the app (full restart for Android icon; hard refresh for Chrome)."
