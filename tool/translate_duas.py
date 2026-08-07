#!/usr/bin/env python3
"""Translate the Hisnul Muslim duas into another language.

    ANTHROPIC_API_KEY=sk-ant-... python tool/translate_duas.py ru

Writes assets/hadith/duas_<lang>.json, keyed by the pack's `hadith_id`:

    {"15": "О Аллах, хвала Тебе...", ...}

Keyed by `hadith_id`, not `hadith_number`: three duas share a number with
another, and a colliding key silently gives one dua another's translation.

The app overlays that on the English translation per entry
(lib/data/machine_translations.dart), so a partial run is still useful and a
missing key silently keeps the English. The screen that shows the result says
plainly that it is machine-translated.
"""

import gzip
import os
import re
import sqlite3
import sys
import tempfile

import claude_translate

HERE = os.path.dirname(__file__)
PACK = os.path.join(HERE, "..", "assets", "hadith", "packs", "hisnul-muslim.db.gz")
OUT_DIR = os.path.join(HERE, "..", "assets", "hadith")

SYSTEM = """You translate Islamic supplications (duas) from Hisnul Muslim.

Rules:
- Translate the English rendering into {language}. Use the Arabic only to \
resolve ambiguity in the English; never translate the transliteration itself.
- Keep the register plain and reverent. No commentary, no footnotes, no added \
honorifics that are not in the source.
- Keep "Allah" as the name of God, in {language}'s usual transliteration.
- Preserve paragraph breaks. Do not add or drop sentences.
- Reply with a JSON object mapping each given id to its translation, and \
nothing else."""

SEPARATOR = re.compile(r"¤\s*-{3,}\s*¤")


def clean(english):
    """Drop the transliteration half -- the app splits on the same marker."""
    parts = SEPARATOR.split(english)
    return (parts[-1] if len(parts) > 1 else parts[0]).replace("¤", "\n").strip()


def load_duas():
    tmp = os.path.join(tempfile.gettempdir(), "hisnul-muslim-translate.db")
    if not os.path.exists(tmp):
        with open(tmp, "wb") as handle:
            handle.write(gzip.open(PACK, "rb").read())
    connection = sqlite3.connect(tmp)
    rows = connection.execute(
        "select hadith_id, arabic, english from hadith order by seq"
    ).fetchall()
    connection.close()
    return [
        {"id": str(hadith_id), "arabic": arabic, "english": clean(english or "")}
        for hadith_id, arabic, english in rows
        if clean(english or "")
    ]


def main():
    code = sys.argv[1] if len(sys.argv) > 1 else "ru"
    language = claude_translate.language_name(code)
    claude_translate.run(
        load_duas(),
        os.path.join(OUT_DIR, "duas_%s.json" % code),
        SYSTEM.format(language=language),
    )


if __name__ == "__main__":
    main()
