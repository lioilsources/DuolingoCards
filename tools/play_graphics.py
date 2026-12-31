#!/usr/bin/env python3
"""Render the two graphics Google Play requires but the App Store does not.

    python3 tools/play_graphics.py

  store/play_graphics/icon-512.png      512x512, no alpha — the store icon
  store/play_graphics/feature-1024x500.png  the banner at the top of the listing

Play rejects an icon with an alpha channel, and the listing cannot be
submitted at all without a feature graphic. Both are derived from
assets/icon/icon_master.png so they cannot drift from the app's own icon.

The banner carries no screenshot, which Play crops hard on small screens.
Instead it is a wall of cards from the newest decks behind the name, so even a
cropped corner still shows what the app is made of.
"""
import pathlib

from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
ICON = ROOT / "assets" / "icon" / "icon_master.png"
OUT = ROOT / "store" / "play_graphics"

FONT = "/System/Library/Fonts/SFNS.ttf"
INK = (24, 32, 46)
MUTED = (108, 122, 143)
# The deck palette's lavender and rose, so the listing matches the app.
BG_LEFT = (243, 240, 248)
BG_RIGHT = (251, 234, 234)


def font(size, weight=None):
    f = ImageFont.truetype(FONT, size)
    if weight is not None:
        try:
            f.set_variation_by_axes([weight])
        except Exception:
            pass
    return f


def flatten(im, bg=(255, 255, 255)):
    if im.mode != "RGBA":
        return im.convert("RGB")
    out = Image.new("RGB", im.size, bg)
    out.paste(im, (0, 0), im)
    return out


def store_icon():
    icon = flatten(Image.open(ICON)).resize((512, 512), Image.LANCZOS)
    path = OUT / "icon-512.png"
    icon.save(path, "PNG")
    return path, icon.size


# The new decks, both looks each: the banner is a wall of them behind the name.
FEATURE_WALL = [
    ("dinosaurs", "photo", "dino.t_rex", "en"),
    ("construction-machines", "claymation", "machine.excavator", "de"),
    ("dinosaurs", "linocut", "dino.triceratops", "fr"),
    ("construction-machines", "photo", "machine.bulldozer", "es-419"),
    ("dinosaurs", "photo", "dino.stegosaurus", "cs"),
    ("construction-machines", "claymation", "machine.dump_truck", "pt-BR"),
    ("dinosaurs", "linocut", "dino.brachiosaurus", "id"),
    ("construction-machines", "photo", "machine.tower_crane", "tr"),
    ("dinosaurs", "photo", "dino.pteranodon", "fr"),
    ("construction-machines", "claymation", "machine.wheel_loader", "en"),
    ("dinosaurs", "linocut", "dino.spinosaurus", "de"),
    ("construction-machines", "photo", "machine.excavator", "cs"),
    ("dinosaurs", "photo", "dino.triceratops", "es-419"),
    ("construction-machines", "claymation", "machine.road_roller", "fr"),
    ("dinosaurs", "linocut", "dino.t_rex", "pt-BR"),
    ("construction-machines", "photo", "machine.mobile_crane", "de"),
]


def feature_graphic():
    import random

    import store_header as sh

    w, h = 1024, 500
    canvas = Image.new("RGBA", (w, h))
    draw = ImageDraw.Draw(canvas)
    for x in range(w):
        t = x / w
        draw.line([(x, 0), (x, h)],
                  fill=tuple(int(a + (b - a) * t)
                             for a, b in zip(BG_LEFT, BG_RIGHT)) + (255,))

    # Brick-laid wall of cards over the whole banner, slightly tilted.
    rng = random.Random(11)
    card_w = 150
    step_x, step_y = 158, 196
    for r in range(-1, 4):
        shift = step_x / 2 if r % 2 else 0
        for c in range(-1, 7):
            centre = (c * step_x + shift + rng.uniform(-6, 6),
                      r * step_y + 40 + rng.uniform(-6, 6))
            spec = FEATURE_WALL[(r * 5 + c) % len(FEATURE_WALL)]
            sh.place(canvas, sh.card(spec, card_w), centre,
                     rng.uniform(-7, 7))

    # The name on a frosted panel, left of centre, clear of Play's crop.
    panel = (60, 122, 628, 378)
    veil = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(veil).rounded_rectangle(panel, radius=44,
                                           fill=(255, 255, 255, 250))
    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        (panel[0], panel[1] + 10, panel[2], panel[3] + 10), radius=44,
        fill=(40, 30, 60, 70))
    from PIL import ImageFilter
    canvas.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(14)))
    canvas.alpha_composite(veil)

    icon = Image.open(ICON).convert("RGBA").resize((192, 192), Image.LANCZOS)
    mask = Image.new("L", icon.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, 191, 191], radius=44, fill=255)
    canvas.paste(icon, (panel[0] + 32, panel[1] + 32), mask)

    draw = ImageDraw.Draw(canvas)
    x = panel[0] + 32 + 192 + 34
    draw.text((x, 158), "Lexify", font=sh.font(80), fill=INK)
    draw.text((x, 262), "Picture flashcards", font=font(28, 500), fill=MUTED)
    draw.text((x, 298), "30 languages", font=font(28, 500), fill=MUTED)

    path = OUT / "feature-1024x500.png"
    canvas.convert("RGB").save(path, "PNG")
    return path, (w, h)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for path, size in (store_icon(), feature_graphic()):
        print(f"{str(path.relative_to(ROOT)):<44} {size[0]}x{size[1]}")


if __name__ == "__main__":
    main()
