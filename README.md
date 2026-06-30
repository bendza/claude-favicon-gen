# favicon-gen — a Claude Code skill

Generate a **complete favicon set** from a single image, the same output a site
like [favicon.io](https://favicon.io) or
[realfavicongenerator](https://realfavicongenerator.net) produces — but run
**locally** with ImageMagick, so your logo never gets uploaded to a third-party
service.

Ask Claude Code something like *"generate favicons from this logo"* and it runs
the bundled script for you.

## What it produces

From one master image (`logo.png`, ideally ≥512px square) it writes:

- `favicon.ico` (multi-resolution: 16/32/48)
- `favicon-16x16.png`, `favicon-32x32.png`
- `apple-touch-icon.png` (180×180, flattened opaque for iOS)
- `android-chrome-192x192.png`, `android-chrome-512x512.png`
- `site.webmanifest` (if absent)
- the `<link>` tags to paste into `<head>` / Next.js `metadata.icons`

## Install (as a Claude Code plugin)

```
/plugin marketplace add bendza/claude-favicon-gen
/plugin install favicon-gen@favicon-gen
```

Then just ask Claude to "make a favicon from this image" and it picks up the skill.

## Use the script directly (no Claude needed)

```bash
bash favicon-gen/skills/favicon-gen/make-favicons.sh path/to/logo.png path/to/public
```

Requires [ImageMagick](https://imagemagick.org). The script auto-installs it via
`brew` / `apt-get` / `dnf` if it's missing, and works with both ImageMagick 7
(`magick`) and 6 (`convert`).

## Notes

- **Next.js App Router:** also copy `favicon.ico` to `src/app/favicon.ico` — that
  path takes precedence at `/favicon.ico`.
- **Chrome extension (MV3):** wants `icon-16/32/48/128.png` in `public/icons/`
  instead of this web set; the [SKILL.md](favicon-gen/skills/favicon-gen/SKILL.md)
  has the one-liner.
- **Transparent marks:** if your source logo is transparent, composite it onto a
  background first so it isn't invisible at small sizes (see SKILL.md → "Prep a
  master").
- **Caching:** favicons cache hard. After deploy, purge your CDN and check in an
  incognito tab.

## License

MIT — see [LICENSE](LICENSE).
