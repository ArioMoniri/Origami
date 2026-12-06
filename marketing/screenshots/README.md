# Origami marketing stills

A small Next.js editor for the Mac marketing deck and the header image, built
from the [app-store-screenshots](https://github.com/ParthJadhav/app-store-screenshots)
template (its test harness and the device frames Origami does not use were
removed). Origami is not distributed through the Mac App Store; the 16:10 deck
is used on the release page and in posts.

| Deck | Export | Used as |
|---|---|---|
| `mac` (5 slides) | `export/mac/2880x1800/`, `export/mac/1280x800/` | release page, posts |
| `creative-header` | `export/creative-header/3840x1646/` | cropped to `docs/media/social-preview.png` (1280 × 640) and `docs/media/banner.png` (1600 × 800) |

## Edit

```sh
cd marketing/screenshots
npm install
npm run dev        # http://localhost:3000, pick the Mac tab
```

The editor saves to `app-store-screenshots.json`.

## Rebuild from scratch

```sh
npm run deck       # regenerate app-store-screenshots.json (scripts/build-deck.mjs)
npm run export     # headless export into export/ (needs Playwright with Chromium)
bash scripts/social.sh   # crop the header into docs/media/
```

`npm run deck` uses real captures from `docs/media/` (`fullscreen-1…3.png`,
`hud.png`, `settings-gestures.png`, `settings-general.png`) when they exist. A
slide whose capture is missing shows a drawn stand-in desktop from
`public/screenshots/standin/`, which `marketing/video/scripts/stills.sh` renders
together with the paper ground and the diagram in `public/art/`.

## Notes

- Theme `origami-paper` in `src/lib/constants.ts`: the icon's paper and ink,
  with seal red as the only accent.
- Headlines are set in Newsreader and the interface in Inter, both under the SIL
  Open Font License and bundled in `public/fonts/`.
- `public/frames/mac.png` is Apple's MacBook Air bezel from Apple Design
  Resources, shipped with the template. Apple licenses it for showing apps that
  run on Apple platforms.
