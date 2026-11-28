#!/usr/bin/env python3
"""Check the App Store listing text in fastlane/metadata/ before uploading.

    python3 tools/check_listing.py

App Store Connect rejects an over-long field only at submission, one locale at
a time, and says nothing at all about keyword budget wasted on words Apple
already indexes. This catches both:

  - subtitle ≤ 30, keywords ≤ 100, promotional text ≤ 170 characters;
  - keywords: comma-separated with no spaces around commas, no duplicates, and
    no word that is already in the app name or that locale's subtitle.

The tree is `fastlane deliver`'s layout, so the same files upload with
`fastlane deliver --skip_binary_upload --skip_screenshots` once fastlane is
set up; until then they are copy-paste sources, one folder per locale.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
META = ROOT / "fastlane" / "metadata"
APP_NAME = "Lexify"
LIMITS = {"subtitle.txt": 30, "keywords.txt": 100, "promotional_text.txt": 170}


def words(text):
    return {w for w in re.split(r"[\s,.:;!?·/–—、，。]+", text.lower()) if w}


def main():
    problems = []
    locales = sorted(d for d in META.iterdir() if d.is_dir() and d.name != "android")
    for loc in locales:
        fields = {}
        for name, limit in LIMITS.items():
            path = loc / name
            if not path.exists():
                problems.append(f"{loc.name}: missing {name}")
                continue
            text = path.read_text().strip()
            fields[name] = text
            if len(text) > limit:
                problems.append(
                    f"{loc.name}/{name}: {len(text)} > {limit} characters")

        kw = fields.get("keywords.txt", "")
        terms = kw.split(",")
        if any(t != t.strip() or not t for t in terms):
            problems.append(f"{loc.name}/keywords.txt: space or empty term around a comma")
        dupes = {t for t in terms if terms.count(t) > 1}
        if dupes:
            problems.append(f"{loc.name}/keywords.txt: repeated {sorted(dupes)}")
        indexed = words(APP_NAME) | words(fields.get("subtitle.txt", ""))
        wasted = sorted(words(kw) & indexed)
        if wasted:
            problems.append(
                f"{loc.name}/keywords.txt: already in name/subtitle {wasted}")

        print(f"{loc.name:<8} subtitle {len(fields.get('subtitle.txt', '')):>2}/30  "
              f"keywords {len(kw):>3}/100  "
              f"promo {len(fields.get('promotional_text.txt', '')):>3}/170")

    for p in problems:
        print("✗", p, file=sys.stderr)
    sys.exit(1 if problems else 0)


if __name__ == "__main__":
    main()
