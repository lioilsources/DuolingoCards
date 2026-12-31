# /// script
# requires-python = ">=3.10"
# dependencies = ["openpyxl>=3.1"]
# ///
"""Export shipped card texts as one spreadsheet per language for proofreaders.

Reads the bundled decks (assets/decks/*.json), which is exactly what the app
ships, and writes run/proofreading/lexify-<lang>.xlsx. Each row is one string:
deck, card key, field, the English pivot, the current text and empty
"Correction" and "Note" columns. Deck, Key and Field map one-to-one to
decks/<deck>/i18n/<lang>.yaml (cards.<key>.<field>, or title), so corrections
can be applied back to the source.

Usage:
    uv run tools/export_proofreading.py [--out DIR] [LANG ...]
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

from openpyxl import Workbook
from openpyxl.styles import Alignment, Font, PatternFill

ROOT = Path(__file__).resolve().parent.parent
DECKS = ROOT / "assets" / "decks"
PIVOT = "en"
FIELDS = ("label", "summary", "info")
RTL = {"ar", "he", "fa", "ur", "yi"}

GUIDE = [
    "Lexify flashcards: proofreading sheet",
    "",
    "Each row is one text shown in the app. The English column is the source.",
    "Read the text in your language and, if it is wrong or unnatural, write the",
    "full corrected text into the Correction column. Leave Correction empty when",
    "the text is fine. Use Note for questions or comments.",
    "",
    "Fields:",
    "  title   - deck name (shown on the deck cover)",
    "  label   - the word on the front of the card; short, the everyday word",
    "  summary - one short line under the word",
    "  info    - a few sentences of facts on the back of the card",
    "",
    "Please do not change the Deck, Key and Field columns or reorder rows.",
    "Audience: learners aged 13 and up. Keep it accurate and plain.",
]


def load_decks() -> list[dict]:
    return [json.loads(p.read_text("utf-8")) for p in sorted(DECKS.glob("*.json"))]


def rows_for(decks: list[dict], lang: str):
    for d in decks:
        slug = d["deck"]
        titles = d.get("titles", {})
        yield slug, "", "title", titles.get(PIVOT, ""), titles.get(lang, "")
        for card in d["cards"]:
            for field in FIELDS:
                values = card.get(field) or {}
                yield slug, card["key"], field, values.get(PIVOT, ""), values.get(lang, "")


def write_book(decks: list[dict], lang: str, out: Path) -> int:
    wb = Workbook()
    ws = wb.active
    ws.title = "Texts"
    pivot_only = lang == PIVOT
    header = ["Deck", "Key", "Field", "English"]
    if not pivot_only:
        header.append(f"Text ({lang})")
    header += ["Correction", "Note"]
    ws.append(header)
    rtl = lang in RTL
    count = 0
    for slug, key, field, en, text in rows_for(decks, lang):
        row = [slug, key, field, en]
        if not pivot_only:
            row.append(text)
        ws.append(row + ["", ""])
        count += 1

    bold = Font(bold=True)
    fill = PatternFill("solid", fgColor="FFF2CC")
    widths = {"Deck": 20, "Key": 26, "Field": 9, "English": 60}
    text_cols = []
    for idx, name in enumerate(header, start=1):
        col = ws.cell(row=1, column=idx).column_letter
        ws.cell(row=1, column=idx).font = bold
        ws.column_dimensions[col].width = widths.get(name, 60 if name != "Note" else 30)
        if name.startswith("Text") or name == "Correction" or (pivot_only and name == "English"):
            text_cols.append(idx)
        if name == "Correction":
            for r in range(2, count + 2):
                ws.cell(row=r, column=idx).fill = fill
    for r in range(2, count + 2):
        for c in range(1, len(header) + 1):
            ws.cell(row=r, column=c).alignment = Alignment(
                wrap_text=True,
                vertical="top",
                horizontal="right" if rtl and c in text_cols and c != 4 else None,
                readingOrder=2 if rtl and c in text_cols and c != 4 else 0,
            )
    ws.freeze_panes = "A2"
    ws.auto_filter.ref = ws.dimensions

    guide = wb.create_sheet("Read me", 0)
    for line in GUIDE:
        guide.append([line])
    guide["A1"].font = Font(bold=True, size=14)
    guide.column_dimensions["A"].width = 90
    wb.active = 1

    out.parent.mkdir(parents=True, exist_ok=True)
    wb.save(out)
    return count


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("langs", nargs="*", help="languages to export (default: all shipped)")
    ap.add_argument("--out", type=Path, default=ROOT / "run" / "proofreading")
    args = ap.parse_args()

    decks = load_decks()
    shipped = sorted({lang for d in decks for lang in d.get("titles", {})})
    langs = args.langs or shipped
    unknown = sorted(set(langs) - set(shipped))
    if unknown:
        raise SystemExit(f"not shipped: {', '.join(unknown)}; shipped: {', '.join(shipped)}")
    for lang in langs:
        path = args.out / f"lexify-{lang}.xlsx"
        n = write_book(decks, lang, path)
        print(f"{lang}\t{n} rows\t{path.relative_to(ROOT) if path.is_relative_to(ROOT) else path}")


if __name__ == "__main__":
    main()
