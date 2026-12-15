#!/usr/bin/env python3
"""Cut a per-deck promo Short from a raw take of tools/deck_videos.sh.

build/video/<slug>.mov → store/videos/shorts/<date>-<slug>.mp4: 1080×1920,
30 fps, H.264 + silent AAC stereo, with a hook caption over the first
seconds and an end CTA. ffmpeg here has no drawtext, so the captions are PNG
overlays drawn with Pillow in the app's own title face (DynaPuff).

  python3 tools/deck_video_cut.py cars-iconic "Iconic cars in 30 languages"
"""
import argparse
import datetime
import glob
import json
import os
import subprocess
import tempfile

from PIL import Image, ImageDraw, ImageFont

W, H = 1080, 1920
CTA = "Lexify · free on the App Store"


def font(size):
    hits = sorted(glob.glob(os.path.expanduser(
        "~/.pub-cache/git/CuteKidFonts-*/fonts/DynaPuff-Variable.ttf")))
    f = ImageFont.truetype(hits[-1], size)
    try:
        f.set_variation_by_axes([600])
    except Exception:
        pass
    return f


def pill(text, path, y_frac):
    """A dark rounded caption with white text, centred at y_frac of the height."""
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    f = font(62)
    l, t, r, b = d.textbbox((0, 0), text, font=f)
    tw, th = r - l, b - t
    px, py = 44, 30
    cx, cy = W // 2, int(H * y_frac)
    box = (cx - tw // 2 - px, cy - th // 2 - py, cx + tw // 2 + px, cy + th // 2 + py)
    d.rounded_rectangle(box, radius=(box[3] - box[1]) // 2, fill=(20, 20, 24, 225))
    d.text((cx - tw // 2 - l, cy - th // 2 - t), text, font=f, fill="white")
    img.save(path)


def duration(path):
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "json", path],
        check=True, capture_output=True, text=True).stdout
    return float(json.loads(out)["format"]["duration"])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("slug")
    ap.add_argument("hook")
    ap.add_argument("--src", help="raw take (default build/video/<slug>.mov)")
    ap.add_argument("--skip", type=float, default=1.0, help="seconds cut from the start")
    ap.add_argument("--max", type=float, default=30.0, help="longest output, seconds")
    ap.add_argument("--hook-secs", type=float, default=3.5)
    ap.add_argument("--cta-secs", type=float, default=3.0)
    ap.add_argument("--out")
    a = ap.parse_args()

    src = a.src or f"build/video/{a.slug}.mov"
    date = datetime.date.today().isoformat()
    out = a.out or f"store/videos/shorts/{date}-{a.slug}.mp4"
    length = min(duration(src) - a.skip, a.max)
    cta_from = max(length - a.cta_secs, a.hook_secs)

    with tempfile.TemporaryDirectory() as tmp:
        hook_png, cta_png = f"{tmp}/hook.png", f"{tmp}/cta.png"
        pill(a.hook, hook_png, 0.87)
        pill(CTA, cta_png, 0.80)
        vf = (
            f"[0:v]scale={W}:{H}:force_original_aspect_ratio=decrease,"
            f"pad={W}:{H}:(ow-iw)/2:(oh-ih)/2:white,fps=30,setsar=1[v];"
            f"[v][1:v]overlay=0:0:enable='lt(t,{a.hook_secs})'[v1];"
            f"[v1][2:v]overlay=0:0:enable='gte(t,{cta_from:.2f})'[v2]"
        )
        subprocess.run([
            "ffmpeg", "-v", "error", "-y",
            "-ss", str(a.skip), "-t", f"{length:.2f}", "-i", src,
            "-loop", "1", "-i", hook_png,
            "-loop", "1", "-i", cta_png,
            "-f", "lavfi", "-i", "anullsrc=r=44100:cl=stereo",
            "-filter_complex", vf, "-map", "[v2]", "-map", "3:a",
            "-t", f"{length:.2f}",
            "-c:v", "libx264", "-preset", "slow", "-crf", "20", "-pix_fmt", "yuv420p",
            "-c:a", "aac", "-ac", "2", "-movflags", "+faststart", out,
        ], check=True)
    print(out, f"{length:.1f}s")


if __name__ == "__main__":
    main()
