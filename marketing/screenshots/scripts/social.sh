#!/usr/bin/env bash
# Crops the exported creative header (3840 x 1646) to the 2:1 images used on
# GitHub: the repository social preview and the README banner.
set -euo pipefail

cd "$(dirname "$0")/.."
SRC=export/creative-header/3840x1646/01-no-device.png
DEST=../../docs/media

# A 2400 x 1200 window centred on the header's art safe area.
CROP="crop=2400:1200:720:223"
ffmpeg -v error -y -i "$SRC" -vf "$CROP,scale=1280:640:flags=lanczos" "$DEST/social-preview.png"
ffmpeg -v error -y -i "$SRC" -vf "$CROP,scale=1600:800:flags=lanczos" "$DEST/banner.png"
ls -l "$DEST/social-preview.png" "$DEST/banner.png"
