#!/usr/bin/env python3
"""Draw the Origami DMG window background.

Writes background.png (660x400) and background@2x.png (1320x800) next to this
script. build-dmg.sh combines the two into the multi-representation
background.tiff that Finder needs for a sharp Retina background:

    tiffutil -cathidpicheck background.png background@2x.png -out background.tiff

The layout is in points and must match build-dmg.sh: 660x400 window, 128 pt
icons centred at (165, 200) for Origami.app and (495, 200) for Applications.
Nothing important is drawn in the bottom 40 pt, because the window title bar
takes about 28 pt of the window height.

Requires Pillow:  python3 -m pip install Pillow
"""

from __future__ import annotations

import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

WIDTH, HEIGHT = 660, 400          # points
APP_CENTER = (165, 200)
APPS_CENTER = (495, 200)
ICON_SIZE = 128
SUPERSAMPLE = 2                   # draw each output at 2x, then downsample

PAPER = (247, 244, 237)           # soft off-white
PAPER_EDGE = (238, 234, 225)      # barely darker towards the corners
FOLD_DARK = (176, 166, 148)       # valley side of a crease
FOLD_LIGHT = (255, 255, 255)      # mountain side of a crease
INK = (72, 68, 62)                # caption
INK_SOFT = (150, 143, 131)        # arrow

PLATE = (122, 116, 106)           # behind the icon names; see label_plates()
PLATE_SIZE = (132, 28)            # points
PLATE_OFFSET = 81                 # icon centre to the middle of its name

CAPTION = "Drag Origami to Applications"

FONT_CANDIDATES = [
    # macOS
    "/System/Library/Fonts/SFNS.ttf",
    "/System/Library/Fonts/HelveticaNeue.ttc",
    "/System/Library/Fonts/Helvetica.ttc",
    # Linux
    "/usr/share/fonts/opentype/inter/Inter-Medium.otf",
    "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
]


def load_font(size: float) -> ImageFont.FreeTypeFont:
    for candidate in FONT_CANDIDATES:
        if Path(candidate).exists():
            return ImageFont.truetype(candidate, round(size))
    sys.exit("make-background.py: no usable font found; edit FONT_CANDIDATES")


def paper(width: int, height: int) -> Image.Image:
    """Off-white sheet with a faint vignette and a little grain."""
    base = Image.new("RGB", (width, height), PAPER)
    edge = Image.new("RGB", (width, height), PAPER_EDGE)
    mask = Image.new("L", (width, height), 255)
    inset = round(min(width, height) * 0.05)
    ImageDraw.Draw(mask).ellipse(
        (-inset * 3, -inset * 5, width + inset * 3, height + inset * 5), fill=0
    )
    mask = mask.filter(ImageFilter.GaussianBlur(min(width, height) * 0.16))
    base.paste(edge, (0, 0), mask)

    rng = random.Random(20)       # fixed seed: the output is reproducible
    grain = Image.new("L", (width // 2, height // 2))
    grain.putdata([rng.randint(118, 138) for _ in range(grain.width * grain.height)])
    grain = grain.resize((width, height), Image.BILINEAR)
    tint = Image.merge("RGB", (grain, grain, grain))
    return Image.blend(base, Image.composite(tint, base, Image.new("L", base.size, 10)), 1.0)


def crease(layer: ImageDraw.ImageDraw, a, b, scale: float, alpha: int) -> None:
    """One fold: a dark hairline with a light hairline beside it."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    length = math.hypot(dx, dy) or 1.0
    nx, ny = -dy / length * scale * 0.9, dx / length * scale * 0.9
    width = max(1, round(scale))
    layer.line([a, b], fill=FOLD_DARK + (alpha,), width=width)
    layer.line(
        [(a[0] + nx, a[1] + ny), (b[0] + nx, b[1] + ny)],
        fill=FOLD_LIGHT + (min(255, alpha * 3),),
        width=width,
    )


def folds(image: Image.Image, scale: float) -> Image.Image:
    """A sparse crease pattern, as if the sheet had been folded and reopened."""
    layer = Image.new("RGBA", image.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)

    def pt(x: float, y: float):
        return (x * scale, y * scale)

    w, h = WIDTH, HEIGHT
    lines = [
        # the two long diagonals of the preliminary fold
        (pt(0, h * 0.06), pt(w, h * 0.94), 60),
        (pt(0, h * 0.94), pt(w, h * 0.06), 60),
        # book fold down the middle
        (pt(w / 2, 0), pt(w / 2, h), 34),
        # short corner folds
        (pt(0, h * 0.50), pt(w * 0.20, 0), 40),
        (pt(w, h * 0.50), pt(w * 0.80, 0), 40),
        (pt(0, h * 0.50), pt(w * 0.20, h), 40),
        (pt(w, h * 0.50), pt(w * 0.80, h), 40),
    ]
    for a, b, alpha in lines:
        crease(draw, a, b, scale, alpha)

    # Keep the creases out from under the icons and the caption.
    calm = Image.new("L", image.size, 255)
    calm_draw = ImageDraw.Draw(calm)
    for cx, cy in (APP_CENTER, APPS_CENTER):
        r = ICON_SIZE * 0.78
        calm_draw.ellipse(
            (pt(cx - r, cy - r + 8), pt(cx + r, cy + r + 8)), fill=0
        )
    calm_draw.rounded_rectangle((pt(170, 44), pt(490, 100)), radius=28 * scale, fill=0)
    calm_draw.rounded_rectangle((pt(238, 176), pt(422, 224)), radius=24 * scale, fill=0)
    calm = calm.filter(ImageFilter.GaussianBlur(14 * scale))
    alpha = Image.composite(layer.getchannel("A"), Image.new("L", image.size, 0), calm)
    layer.putalpha(alpha)
    return Image.alpha_composite(image.convert("RGBA"), layer)


def arrow(image: Image.Image, scale: float) -> None:
    draw = ImageDraw.Draw(image)
    y = APP_CENTER[1]
    x0 = APP_CENTER[0] + ICON_SIZE / 2 + 36
    x1 = APPS_CENTER[0] - ICON_SIZE / 2 - 36
    stroke = round(2.5 * scale)
    head = 9

    def pt(px: float, py: float):
        return (px * scale, py * scale)

    draw.line([pt(x0, y), pt(x1, y)], fill=INK_SOFT, width=stroke)
    draw.line(
        [pt(x1 - head, y - head), pt(x1, y), pt(x1 - head, y + head)],
        fill=INK_SOFT,
        width=stroke,
        joint="curve",
    )
    r = stroke / 2
    for px, py in ((x0, y), (x1 - head, y - head), (x1 - head, y + head), (x1, y)):
        cx, cy = pt(px, py)
        draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=INK_SOFT)


def caption(image: Image.Image, scale: float) -> None:
    draw = ImageDraw.Draw(image)
    font = load_font(19 * scale)
    draw.text(
        (WIDTH / 2 * scale, 72 * scale), CAPTION, font=font, fill=INK, anchor="mm"
    )


def label_plates(image: Image.Image, scale: float) -> None:
    """A mid-tone plate under each icon's name.

    Finder draws the names in black in the light appearance and in white in
    the dark one, and has no setting for it. On bare paper the white names
    disappear, so each sits on a plate dark enough for white text and light
    enough for black (both about 4.5:1).
    """
    draw = ImageDraw.Draw(image)
    w, h = PLATE_SIZE
    for cx, cy in (APP_CENTER, APPS_CENTER):
        y = cy + PLATE_OFFSET
        draw.rounded_rectangle(
            ((cx - w / 2) * scale, (y - h / 2) * scale, (cx + w / 2) * scale, (y + h / 2) * scale),
            radius=h / 2 * scale,
            fill=PLATE,
        )


def render(factor: int) -> Image.Image:
    scale = factor * SUPERSAMPLE
    image = paper(WIDTH * scale, HEIGHT * scale)
    image = folds(image, scale)
    arrow(image, scale)
    label_plates(image, scale)
    caption(image, scale)
    image = image.convert("RGB").resize((WIDTH * factor, HEIGHT * factor), Image.LANCZOS)
    return image


def main() -> None:
    out = Path(__file__).resolve().parent
    for factor, name in ((1, "background.png"), (2, "background@2x.png")):
        image = render(factor)
        dpi = 72 * factor
        image.save(out / name, dpi=(dpi, dpi), optimize=True)
        print(f"wrote {out / name} ({image.width}x{image.height}, {dpi} dpi)")


if __name__ == "__main__":
    main()
