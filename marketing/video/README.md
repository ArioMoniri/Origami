# Origami launch video

[Remotion](https://www.remotion.dev) sources for the motion pieces in
`docs/media/`. Dependency versions are pinned in `package.json`.

| Composition | Size | Length | Output |
|---|---|---|---|
| `Launch` | 1920 × 1080, 30 fps | 29.4 s | `docs/media/launch.mp4` |
| `ReadmeHero` | 1280 × 720, 30 fps | 8 s, seamless loop | `docs/media/hero.mp4`, `docs/media/hero.gif` |
| `Social` | 1080 × 1350 (4:5), 30 fps | 14.9 s | `docs/media/social.mp4` |

`DesktopStill`, `DiagramStill`, `Ground` and `GroundWide` are single frames used
by `marketing/screenshots`.

## Render

Needs Node 20 or later and ffmpeg.

```sh
cd marketing/video
npm install
npm run render      # sync captures, render all three, encode into docs/media/
```

Or step by step:

```sh
npm run captures        # copy real captures from docs/media/ (see below)
npm run render:launch   # -> out/launch.mp4
npm run render:hero     # -> out/hero.mp4
npm run render:social   # -> out/social.mp4
bash scripts/encode.sh  # H.264 + faststart, palette-optimised GIF -> docs/media/
bash scripts/stills.sh  # artwork for marketing/screenshots
npm run studio          # preview and scrub in the browser
```

Remotion downloads its own headless browser the first time. Where that is
blocked, point it at one that is already installed:

```sh
ORIGAMI_CHROME=/path/to/chrome-headless-shell npm run render
# or, per command:
npx remotion render src/index.ts Launch out/launch.mp4 --browser-executable=/path/to/chrome
```

## Real captures

`npm run captures` copies these from `docs/media/` into `public/captures/` when
they exist and lists them in `public/captures/manifest.json`:

`demo.mp4`, `hud.png`, `settings-gestures.png`, `onboarding-1.png`, `menu.png`,
`settings-general.png`, `onboarding-2.png`, `onboarding-3.png`,
`settings-about.png`, `dmg.png`, `fullscreen-1.png` … `fullscreen-3.png`

The "in use" scene of `Launch` plays `demo.mp4` if it is there, otherwise shows
the first three screenshots, otherwise falls back to a drawn stand-in desktop.
Run `npm run captures` again and re-render after adding captures.

## Layout

```
src/Root.tsx                  compositions and scene timing
src/gesture.ts                gesture timelines: keys, fingers, window frame per frame
src/components/Stage.tsx      display, trackpad and key caps (vector)
src/components/GestureScene.tsx  the move / resize diagram in landscape and portrait
src/components/Fox.tsx        icon tile, fox mark, the unfolding sheet
src/scenes/                   opener, feature cards, footage, end card
public/ai/                    generated photo and clip, see AI_ASSETS.md
public/captures/              synced real captures and their manifest
public/fonts/                 Inter, JetBrains Mono, Newsreader
```

The gesture diagrams are pure functions of the frame number, so `ReadmeHero`
loops exactly: frame 0 and frame 240 are the same state.

## Credits

- Fonts, all under the SIL Open Font License 1.1: [Inter](https://rsms.me/inter/),
  [JetBrains Mono](https://www.jetbrains.com/lp/mono/),
  [Newsreader](https://github.com/productiontype/Newsreader).
- The Command glyph is adapted from [Feather](https://feathericons.com) (MIT).
- `public/ai/` holds two AI-generated assets. Prompts, models and where they are
  used are in [AI_ASSETS.md](AI_ASSETS.md).
