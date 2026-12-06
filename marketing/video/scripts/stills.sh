#!/usr/bin/env bash
# Renders the drawn artwork used by marketing/screenshots: the paper ground,
# the gesture diagram and the stand-in desktops shown when no real capture exists.
set -euo pipefail

cd "$(dirname "$0")/.."
DEST=../screenshots/public
mkdir -p "$DEST/art" "$DEST/screenshots/standin"

still() { # <composition> <output> <frame> <timeline>
  npx remotion still src/index.ts "$1" "$2" --image-format=png \
    --props="{\"frame\":$3,\"timeline\":\"$4\"}" >/dev/null
  echo "  $2"
}

still DesktopStill "$DEST/screenshots/standin/resize.png" 150 loop
still DesktopStill "$DEST/screenshots/standin/move.png" 62 loop
still DesktopStill "$DEST/screenshots/standin/edge.png" 262 launch
still DesktopStill "$DEST/screenshots/standin/spread.png" 190 launch
still DiagramStill "$DEST/art/diagram.png" 150 loop
still Ground "$DEST/art/ground.png" 0 loop
still GroundWide "$DEST/art/ground-wide.png" 0 loop
