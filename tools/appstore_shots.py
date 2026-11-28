#!/usr/bin/env python3
"""Turn raw device screenshots into App Store Connect upload sets.

Raw captures are the wrong size for the store and carry an alpha channel from
the device's rounded corners — App Store Connect rejects both. This flattens
them onto white and produces every size the app's device families require.

    python3 tools/appstore_shots.py [--src DIR] [--out DIR] [--targets iphone-6.9,ipad-13]
                                    [--captions LANG]

Input:  ../ol1n.now/apps/lexify/screenshots/raw/mobile/ios/*.png  (--src to change)
Output: store/appstore_screenshots/<size>/NN_<name>.png  (--out to change;
        `make store-screenshots` writes one set per UI language)

Two fitting strategies, picked per target:

  cover  — the target's aspect matches the capture (both 19.5:9), so scale up
           and trim the few leftover pixels. Nothing meaningful is lost.
  frame  — iPad is 3:4 against a 19.5:9 capture; cropping to it would throw
           away most of the screen. Instead the capture is centred, at full
           height, on a pastel wash — the standard way phone content is shown
           in a tablet listing.

--captions LANG replaces both with the listing layout: a headline from
store/screenshot_captions.json in that language above the whole phone screen,
on every target, in the order a store visitor should meet the scenes.
"""
import glob
import json
import os
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
DEFAULT_SRC = ROOT.parent / "ol1n.now/apps/lexify/screenshots/raw/mobile/ios"
OUT_DIR = ROOT / "store" / "appstore_screenshots"

# App Store Connect's required sizes. iPhone 6.9" is mandatory; iPad 13" is
# mandatory too because the Xcode target declares TARGETED_DEVICE_FAMILY "1,2".
TARGETS = {
    "iphone-6.9": ((1290, 2796), "cover"),
    # App Store Connect's "iPhone with Dynamic Island (medium display)" slot
    # (6.1" / 6.3") takes 1206x2622 or 1179x2556 and nothing larger.
    "iphone-6.3": ((1206, 2622), "cover"),
    "ipad-13": ((2064, 2752), "frame"),
    # Google Play caps phone screenshots at a 2:1 aspect; the raw captures are
    # 2.165:1, so they cannot be uploaded as-is and cannot be cover-cropped to
    # 9:16 without losing a third of the screen. Framing keeps all of it.
    "play-phone": ((1080, 1920), "frame"),
    "play-tablet": ((1920, 1200), "frame"),
}

# Display order in the listing — what the deck looks like before why it is
# worth buying. Anything not listed is appended alphabetically.
ORDER = ["home", "shop", "flags_deck", "flags_card", "card", "card_like",
         "akvarel_style", "shop_languages"]

FRAME_BG = (243, 240, 248)  # pastel lavender, neutral against every deck hue

# With captions the first shot carries the listing: a card mid-swipe says what
# the app is before any menu does. Two near-identical study shots would waste a
# slot, so the plain card goes last.
CAPTION_ORDER = ["card_like", "home", "shop_languages", "akvarel_style",
                 "flags_card", "shop", "flags_deck", "card"]
CAPTIONS = ROOT / "store" / "screenshot_captions.json"
INK = (33, 33, 40)
BG_BOTTOM = (251, 234, 234)  # the deck palette's rose, under FRAME_BG at the top

# The app's own faces where they cover the script (DynaPuff for Latin, Baloo 2
# for Devanagari and Vietnamese, Nunito for Cyrillic — as AppTheme.forContent
# picks them), otherwise the rounded system face closest to them.
_KID = glob.glob(os.path.expanduser("~/.pub-cache/git/CuteKidFonts-*/fonts/"))
_SYS = "/System/Library/Fonts/"


def _kid(name):
    return _KID[0] + name if _KID else _SYS + "SFNSRounded.ttf"


FONTS = {
    "hi": _kid("Baloo2-Variable.ttf"), "vi": _kid("Baloo2-Variable.ttf"),
    "ru": _kid("Nunito-Variable.ttf"), "el": _SYS + "SFNSRounded.ttf",
    # SF Arabic and SF Hebrew (rounded or not) have no digits — "17 שפות"
    # came out as boxes; Arial carries both scripts and the numerals.
    "ar": _SYS + "Supplemental/Arial Bold.ttf",
    "he": _SYS + "Supplemental/Arial Bold.ttf",
    "ja": _SYS + "ヒラギノ丸ゴ ProN W4.ttc", "ko": _SYS + "AppleSDGothicNeo.ttc",
    "zh-Hans": _SYS + "Hiragino Sans GB.ttc",
    "zh-Hant": _SYS + "STHeiti Medium.ttc",
}
# Written without spaces (Korean has them, so it wraps like everything else).
CJK = {"ja", "zh-Hans", "zh-Hant"}
BREAK = "\u200b"


def flatten(im):
    """Drop the alpha channel; App Store Connect rejects screenshots with one."""
    if im.mode != "RGBA":
        return im.convert("RGB")
    bg = Image.new("RGB", im.size, (255, 255, 255))
    bg.paste(im, (0, 0), im)
    return bg


def cover(im, size):
    """Scale to fill [size], centre-cropping whatever overflows."""
    tw, th = size
    scale = max(tw / im.width, th / im.height)
    scaled = im.resize(
        (round(im.width * scale), round(im.height * scale)), Image.LANCZOS)
    left = (scaled.width - tw) // 2
    top = (scaled.height - th) // 2
    return scaled.crop((left, top, left + tw, top + th))


def frame(im, size):
    """Centre the capture on a pastel wash, with a rounded edge and shadow."""
    tw, th = size
    margin = round(th * 0.06)
    scale = (th - 2 * margin) / im.height
    shot = im.resize(
        (round(im.width * scale), round(im.height * scale)), Image.LANCZOS)

    radius = round(shot.width * 0.045)
    mask = Image.new("L", shot.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, shot.width - 1, shot.height - 1], radius=radius, fill=255)

    canvas = Image.new("RGB", size, FRAME_BG)
    pos = ((tw - shot.width) // 2, (th - shot.height) // 2)

    shadow = Image.new("RGBA", size, (0, 0, 0, 0))
    shadow.paste((15, 23, 42, 70), (pos[0], pos[1] + round(margin * 0.35)), mask)
    shadow = shadow.filter(ImageFilter.GaussianBlur(round(margin * 0.5)))
    canvas.paste(shadow, (0, 0), shadow)

    canvas.paste(shot, pos, mask)
    return canvas


def caption_font(lang, size):
    path = FONTS.get(lang, _kid("DynaPuff-Variable.ttf"))
    index = 6 if path.endswith("AppleSDGothicNeo.ttc") else 0  # Bold
    f = ImageFont.truetype(path, size, index=index)
    try:
        f.set_variation_by_axes([650])
    except Exception:
        pass  # not a variable font
    return f


def missing_glyphs(font, text):
    """Characters [font] would draw as its .notdef box."""
    notdef = font.getmask("\uffff").getbbox()
    return sorted({c for c in text if not c.isspace()
                   and font.getmask(c).getbbox() == notdef})


def wrap(draw, text, font, width, lang):
    """One line if it fits, else the two-line split with the shorter long line.

    Japanese and Chinese break only where the caption says so with a zero-width
    space (between words: an arbitrary cut splits 単語 or 17), else after a
    comma; everything else only at spaces."""
    if draw.textlength(text.replace(BREAK, ""), font=font) <= width:
        return [text.replace(BREAK, "")]
    if lang in CJK:
        mark = BREAK if BREAK in text else next(
            (c for c in "，、" if c in text), None)
        if mark is None:
            return [text]
        parts = text.split(mark) if mark == BREAK else \
            [p + mark for p in text.split(mark)[:-1]] + [text.split(mark)[-1]]
        splits = [("".join(parts[:i]).replace(BREAK, ""),
                   "".join(parts[i:]).replace(BREAK, ""))
                  for i in range(1, len(parts))]
    else:
        words = text.split(" ")
        splits = [(" ".join(words[:i]), " ".join(words[i:]))
                  for i in range(1, len(words))]
    if not splits:
        return [text]
    return list(min(splits, key=lambda p: max(
        draw.textlength(p[0], font=font), draw.textlength(p[1], font=font))))


def draw_caption(canvas, text, lang, box, size):
    """Centre [text] in [box], at [size] or as much less as two lines need."""
    x0, y0, x1, y1 = box
    draw = ImageDraw.Draw(canvas)
    lost = missing_glyphs(caption_font(lang, size), text.replace(BREAK, ""))
    if lost:
        raise SystemExit(f"{lang}: caption font has no glyph for {lost} in {text!r}")
    while True:
        font = caption_font(lang, size)
        lines = wrap(draw, text, font, x1 - x0, lang)
        lead = round(size * 1.22)
        widest = max(draw.textlength(l, font=font) for l in lines)
        if (len(lines) <= 2 and widest <= x1 - x0
                and lead * len(lines) <= y1 - y0) or size < 24:
            break
        size -= 4
    y = y0 + ((y1 - y0) - lead * len(lines)) // 2
    for line in lines:
        draw.text(((x0 + x1) // 2, y + lead // 2), line, font=font, fill=INK,
                  anchor="mm", language=lang.split("-")[0])
        y += lead


def wash(size):
    """Top-to-bottom gradient from the lavender to the rose."""
    w, h = size
    col = Image.new("RGB", (1, h))
    for y in range(h):
        t = y / max(h - 1, 1)
        col.putpixel((0, y), tuple(
            round(a + (b - a) * t) for a, b in zip(FRAME_BG, BG_BOTTOM)))
    return col.resize(size)


def phone(canvas, im, box):
    """The capture fitted into [box], rounded and with a soft shadow."""
    x0, y0, x1, y1 = box
    scale = min((x1 - x0) / im.width, (y1 - y0) / im.height)
    shot = im.resize(
        (round(im.width * scale), round(im.height * scale)), Image.LANCZOS)
    radius = round(shot.width * 0.075)
    mask = Image.new("L", shot.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, shot.width - 1, shot.height - 1], radius=radius, fill=255)
    pos = ((x0 + x1 - shot.width) // 2, (y0 + y1 - shot.height) // 2)
    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    blur = round(shot.width * 0.04)
    shadow.paste((15, 23, 42, 60), (pos[0], pos[1] + blur // 2), mask)
    shadow = shadow.filter(ImageFilter.GaussianBlur(blur))
    canvas.paste(shadow, (0, 0), shadow)
    canvas.paste(shot, pos, mask)


def captioned(im, size, text, lang):
    """Headline above the phone; beside it on a landscape (Play tablet) canvas."""
    w, h = size
    canvas = wash(size)
    if w > h:
        draw_caption(canvas, text, lang,
                     (round(w * 0.06), round(h * 0.2), round(w * 0.52), round(h * 0.8)),
                     round(h * 0.1))
        phone(canvas, im,
              (round(w * 0.56), round(h * 0.05), round(w * 0.96), round(h * 0.95)))
    else:
        draw_caption(canvas, text, lang,
                     (round(w * 0.07), round(h * 0.04), round(w * 0.93), round(h * 0.2)),
                     round(h * 0.067))
        phone(canvas, im,
              (round(w * 0.08), round(h * 0.22), round(w * 0.92), round(h * 0.97)))
    return canvas


def sort_key(path):
    stem = path.stem
    return (ORDER.index(stem) if stem in ORDER else len(ORDER), stem)


def main():
    argv = sys.argv[1:]
    src = DEFAULT_SRC
    if "--src" in argv:
        i = argv.index("--src")
        src = pathlib.Path(argv[i + 1])
    out_dir = OUT_DIR
    if "--out" in argv:
        out_dir = pathlib.Path(argv[argv.index("--out") + 1])

    targets = dict(TARGETS)
    if "--targets" in argv:
        names = argv[argv.index("--targets") + 1].split(",")
        targets = {n: TARGETS[n] for n in names}

    captions = None
    if "--captions" in argv:
        lang = argv[argv.index("--captions") + 1]
        captions = json.loads(CAPTIONS.read_text())[lang]
        global ORDER
        ORDER = CAPTION_ORDER

    shots = sorted(src.glob("*.png"), key=sort_key)
    if not shots:
        raise SystemExit(f"no screenshots in {src}")

    for name, (size, mode) in targets.items():
        out = out_dir / name
        out.mkdir(parents=True, exist_ok=True)
        # The numbering shifts whenever a scene is added; drop the old set so
        # no stale NN_<name>.png is left to be uploaded by mistake.
        for old in out.glob("*.png"):
            old.unlink()
        for i, path in enumerate(shots, start=1):
            im = flatten(Image.open(path))
            if captions is not None:
                result = captioned(im, size, captions[path.stem], lang)
            elif mode == "cover":
                result = cover(im, size)
            else:
                result = frame(im, size)
            dest = out / f"{i:02d}_{path.stem}.png"
            result.save(dest, "PNG")
            print(f"{name:<12} {size[0]}x{size[1]}  {dest.name}")


if __name__ == "__main__":
    main()
