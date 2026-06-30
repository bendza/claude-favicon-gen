#!/usr/bin/env bash
# make-favicons.sh — generate a full favicon set from one master image.
# Usage: make-favicons.sh <master-image> <output-dir>
#   <master-image>  a square PNG/SVG, ideally >=512px (transparent or solid bg)
#   <output-dir>    where the files are written (e.g. Jobless-client/public)
#
# Produces: favicon.ico (16/32/48), favicon-16x16.png, favicon-32x32.png,
#           apple-touch-icon.png (180, opaque), android-chrome-192/512.png,
#           and prints the <link> tags + a site.webmanifest snippet.
#
# This is exactly what favicon.io / realfavicongenerator do — locally, via
# ImageMagick, so your logo never leaves your machine.
set -euo pipefail

MASTER="${1:?usage: make-favicons.sh <master-image> <output-dir>}"
OUT="${2:?usage: make-favicons.sh <master-image> <output-dir>}"

# 1) ensure ImageMagick — prefer v7 `magick`, fall back to v6 `convert`
if command -v magick >/dev/null 2>&1; then
  IM="magick"
elif command -v convert >/dev/null 2>&1; then
  IM="convert"   # ImageMagick 6
else
  echo "ImageMagick not found — attempting to install..."
  if command -v brew >/dev/null 2>&1; then
    brew install imagemagick
  elif command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y imagemagick
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y ImageMagick
  else
    echo "ERROR: install ImageMagick first (https://imagemagick.org/script/download.php)." >&2
    exit 1
  fi
  IM=$(command -v magick || command -v convert)
fi

[ -f "$MASTER" ] || { echo "ERROR: master image not found: $MASTER" >&2; exit 1; }
mkdir -p "$OUT"

echo "Generating favicons from $MASTER -> $OUT"
"$IM" "$MASTER" -define icon:auto-resize=48,32,16            "$OUT/favicon.ico"
"$IM" "$MASTER" -resize 16x16                                "$OUT/favicon-16x16.png"
"$IM" "$MASTER" -resize 32x32                                "$OUT/favicon-32x32.png"
# apple-touch must be opaque (no transparent corners on iOS): flatten onto white
"$IM" "$MASTER" -resize 180x180 -background white -flatten   "$OUT/apple-touch-icon.png"
"$IM" "$MASTER" -resize 192x192                              "$OUT/android-chrome-192x192.png"
"$IM" "$MASTER" -resize 512x512                              "$OUT/android-chrome-512x512.png"

# site.webmanifest (only write if absent — don't clobber a customized one)
if [ ! -f "$OUT/site.webmanifest" ]; then
  cat > "$OUT/site.webmanifest" <<'JSON'
{
  "name": "",
  "short_name": "",
  "icons": [
    { "src": "/android-chrome-192x192.png", "sizes": "192x192", "type": "image/png" },
    { "src": "/android-chrome-512x512.png", "sizes": "512x512", "type": "image/png" }
  ],
  "theme_color": "#ffffff",
  "background_color": "#ffffff",
  "display": "standalone"
}
JSON
  echo "Wrote site.webmanifest (fill in name/short_name)."
fi

echo
echo "Done. Files written to $OUT"
echo "----- Paste into <head> (or Next.js metadata.icons) -----"
cat <<'HTML'
<link rel="icon" href="/favicon.ico" sizes="any" />
<link rel="icon" type="image/png" sizes="16x16" href="/favicon-16x16.png" />
<link rel="icon" type="image/png" sizes="32x32" href="/favicon-32x32.png" />
<link rel="apple-touch-icon" sizes="180x180" href="/apple-touch-icon.png" />
<link rel="manifest" href="/site.webmanifest" />
HTML
