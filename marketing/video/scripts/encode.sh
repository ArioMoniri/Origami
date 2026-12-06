#!/usr/bin/env bash
# Turns Remotion's renders in out/ into the files committed under docs/media/.
# Usage: bash scripts/encode.sh   (after the three `npm run render:*` steps)
set -euo pipefail

cd "$(dirname "$0")/.."
OUT=out
DEST=../../docs/media
mkdir -p "$DEST"

# H.264, yuv420p, moov atom first so the videos start playing while they load.
encode() { # <input> <output> <crf>
  ffmpeg -v error -y -i "$1" -an -c:v libx264 -preset slow -crf "$3" \
    -pix_fmt yuv420p -movflags +faststart "$2"
}

encode "$OUT/launch.mp4" "$DEST/launch.mp4" 21
encode "$OUT/hero.mp4" "$DEST/hero.mp4" 20
encode "$OUT/social.mp4" "$DEST/social.mp4" 21

# README loop as a GIF: one palette built from the whole clip, then applied
# with light ordered dithering so the flat paper tones stay flat.
GIF_FILTER="fps=15,scale=960:-1:flags=lanczos"
ffmpeg -v error -y -i "$OUT/hero.mp4" \
  -vf "$GIF_FILTER,palettegen=max_colors=96:stats_mode=diff" "$OUT/hero-palette.png"
ffmpeg -v error -y -i "$OUT/hero.mp4" -i "$OUT/hero-palette.png" \
  -lavfi "$GIF_FILTER [x]; [x][1:v] paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" \
  -loop 0 "$DEST/hero.gif"

ls -l "$DEST"/launch.mp4 "$DEST"/hero.mp4 "$DEST"/hero.gif "$DEST"/social.mp4
