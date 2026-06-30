---
name: favicon-gen
description: Generate a complete favicon set (favicon.ico, PNGs, apple-touch, android-chrome, webmanifest, link tags) from one master image using ImageMagick — locally, no upload to a third-party site. Use when the user wants to create/update a favicon or app icons from a logo, asks "generate favicons", "make a favicon", "update the favicon", or "turn this logo into icons".
---

# Favicon generator

Generates a full favicon set from a single master image, the same output a
site like favicon.io / realfavicongenerator produces — but run locally with
ImageMagick, so the logo never leaves the machine.

## When to use
- "Generate / update the favicon from this logo"
- "Make app icons / favicons for the client"
- After a rebrand, to refresh all icon assets

## How to run
The work is done by `make-favicons.sh` in this skill folder.

```bash
bash <skill-dir>/make-favicons.sh <master-image> <output-dir>
```

- `<master-image>` — a square image, ideally >=512px (PNG or SVG). Bold, simple
  marks read best at 16px. If the source is a transparent mark, first composite
  it onto a background (see "Prep a master" below) so it isn't invisible.
- `<output-dir>` — usually the web app's `public/` directory.

The script:
1. Installs ImageMagick (brew / apt / dnf) if neither `magick` nor `convert` is present.
2. Writes `favicon.ico` (16/32/48), `favicon-16x16.png`, `favicon-32x32.png`,
   `apple-touch-icon.png` (180, flattened opaque for iOS), and
   `android-chrome-192/512.png`.
3. Writes `site.webmanifest` if absent.
4. Prints the `<link>` tags to paste into `<head>` / Next.js `metadata.icons`.

## Prep a master (optional, if starting from a bare transparent mark)
To put a transparent mark on a white rounded square first:
```bash
magick -size 512x512 xc:none -fill white -draw "roundrectangle 0,0,511,511,104,104" /tmp/sq.png
magick /tmp/sq.png \( mark.png -resize x400 \) -gravity center -composite master.png
```
To turn an AI-generated icon on a flat white bg into a transparent mark:
```bash
magick gen.png -fuzz 14% -transparent white -trim +repage mark.png
```

## Placement notes
- **Next.js App Router**: also copy `favicon.ico` to `src/app/favicon.ico`
  (App Router serves that one at `/favicon.ico` and it takes precedence).
- **Chrome extension (MV3)**: it wants `icon-16/32/48/128.png` in `public/icons/`,
  not this web set. Generate those with: `for s in 16 32 48 128; do magick master.png -resize ${s}x${s} icons/icon-$s.png; done`.

## Cache busting after deploy (Cloudflare)
Favicons cache very aggressively (browser + CDN). After deploying new files:
1. Purge the CDN (Cloudflare → Caching → Purge: `/favicon.ico`, `/favicon-32x32.png`, `/apple-touch-icon.png`).
2. Verify origin: `curl -sI https://SITE/favicon.ico` (expect 200, new size).
3. The browser tab favicon is the stickiest — check in incognito or reopen the tab.
