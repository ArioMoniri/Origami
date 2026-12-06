#!/usr/bin/env python3
"""Draw the Origami DMG window background.

Writes background.png (680x440) and background@2x.png (1360x880) next to this
script. build-dmg.sh combines the two into the multi-representation
background.tiff that Finder needs for a sharp Retina background:

    tiffutil -cathidpicheck background.png background@2x.png -out background.tiff

The layout is in points and must match build-dmg.sh: a 680x468 window (the
title bar takes 28 pt, leaving 680x440 for this picture), 128 pt icons centred
at (180, 232) for Origami.app and (500, 232) for Applications. Nothing
important is drawn in the bottom 60 pt, so a Finder path bar or status bar can
cover it without hiding anything.

Requires Pillow:  python3 -m pip install Pillow
"""

from __future__ import annotations

import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

WIDTH, HEIGHT = 680, 440          # points
APP_CENTER = (180, 232)
APPS_CENTER = (500, 232)
ICON_SIZE = 128
SUPERSAMPLE = 2                   # draw each output at 2x, then downsample

PAPER = (247, 244, 237)           # soft off-white
PAPER_EDGE = (238, 234, 225)      # barely darker towards the corners
FOLD_DARK = (176, 166, 148)       # valley side of a crease
FOLD_LIGHT = (255, 255, 255)      # mountain side of a crease
INK = (72, 68, 62)                # caption
INK_SOFT = (150, 143, 131)        # arrow

ACCENT = (198, 86, 58)            # vermilion, used once
TILE_SIZE = 184                   # the soft tile each icon sits on

CAPTION = "Drag Origami to Applications"
SUBCAPTION = "Then open it and hold Option + Command over any window"

FONT_CANDIDATES = [
    # macOS
    "/System/Library/Fonts/SFNS.ttf",
    "/System/Library/Fonts/HelveticaNeue.ttc",
    "/System/Library/Fonts/Helvetica.ttc",
    # Linux
    "/usr/share/fonts/opentype/inter/InterDisplay-SemiBold.otf",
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
    calm_draw.rounded_rectangle((pt(120, 40), pt(560, 118)), radius=30 * scale, fill=0)
    calm_draw.rounded_rectangle((pt(250, 170), pt(430, 250)), radius=30 * scale, fill=0)
    calm = calm.filter(ImageFilter.GaussianBlur(14 * scale))
    alpha = Image.composite(layer.getchannel("A"), Image.new("L", image.size, 0), calm)
    layer.putalpha(alpha)
    return Image.alpha_composite(image.convert("RGBA"), layer)


def tiles(image: Image.Image, scale: float) -> Image.Image:
    """A soft raised tile under each icon, so the pair reads as two places."""
    base = image.convert("RGBA")
    shadow = Image.new("RGBA", base.size, (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(shadow)
    top = Image.new("RGBA", base.size, (0, 0, 0, 0))
    tdraw = ImageDraw.Draw(top)
    half = TILE_SIZE / 2
    for cx, cy in (APP_CENTER, APPS_CENTER):
        cy = cy + 10                      # the icon name sits below the icon
        box = ((cx - half) * scale, (cy - half) * scale, (cx + half) * scale, (cy + half) * scale)
        lower = (box[0], box[1] + 6 * scale, box[2], box[3] + 6 * scale)
        sdraw.rounded_rectangle(lower, radius=34 * scale, fill=(96, 84, 62, 46))
        tdraw.rounded_rectangle(box, radius=34 * scale, fill=(255, 253, 248, 150),
                                outline=(255, 255, 255, 220), width=max(1, round(scale)))
    shadow = shadow.filter(ImageFilter.GaussianBlur(12 * scale))
    return Image.alpha_composite(Image.alpha_composite(base, shadow), top)


def arrow(image: Image.Image, scale: float) -> None:
    """A dashed arc from the app to the folder, like the path of a thrown plane."""
    draw = ImageDraw.Draw(image)
    y = APP_CENTER[1] + 4
    x0 = APP_CENTER[0] + TILE_SIZE / 2 + 16
    x1 = APPS_CENTER[0] - TILE_SIZE / 2 - 16
    cx, cy = (x0 + x1) / 2, y - 44
    stroke = round(2.6 * scale)

    def at(t: float):
        u = 1 - t
        return (u * u * x0 + 2 * u * t * cx + t * t * x1, u * u * y + 2 * u * t * cy + t * t * y)

    steps = 240
    points = [at(i / steps) for i in range(steps + 1)]
    dash, gap = 9.0, 7.0
    travelled, pen_down, start = 0.0, True, points[0]
    for a, b in zip(points, points[1:]):
        seg = math.hypot(b[0] - a[0], b[1] - a[1])
        travelled += seg
        limit = dash if pen_down else gap
        if travelled >= limit:
            if pen_down:
                draw.line([(start[0] * scale, start[1] * scale), (b[0] * scale, b[1] * scale)],
                          fill=INK_SOFT, width=stroke)
            pen_down, travelled, start = not pen_down, 0.0, b
    # arrowhead along the curve's end direction
    ex, ey = points[-1]
    px, py = points[-8]
    ang = math.atan2(ey - py, ex - px)
    head = 11
    for side in (-1, 1):
        hx = ex - head * math.cos(ang + side * 0.5)
        hy = ey - head * math.sin(ang + side * 0.5)
        draw.line([(hx * scale, hy * scale), (ex * scale, ey * scale)], fill=ACCENT, width=stroke)
    r = stroke / 2
    draw.ellipse((ex * scale - r, ey * scale - r, ex * scale + r, ey * scale + r), fill=ACCENT)


def caption(image: Image.Image, scale: float) -> None:
    draw = ImageDraw.Draw(image)
    draw.text((WIDTH / 2 * scale, 66 * scale), CAPTION, font=load_font(23 * scale),
              fill=INK, anchor="mm")
    small = None
    for candidate in ("/usr/share/fonts/opentype/inter/Inter-Regular.otf",
                      "/System/Library/Fonts/SFNS.ttf"):
        if Path(candidate).exists():
            small = ImageFont.truetype(candidate, round(12.5 * scale))
            break
    small = small or load_font(12.5 * scale)
    draw.text((WIDTH / 2 * scale, 95 * scale), SUBCAPTION, font=small,
              fill=INK_SOFT, anchor="mm")


def render(factor: int) -> Image.Image:
    scale = factor * SUPERSAMPLE
    image = paper(WIDTH * scale, HEIGHT * scale)
    image = folds(image, scale)
    image = tiles(image, scale)
    arrow(image, scale)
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
