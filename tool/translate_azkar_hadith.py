#!/usr/bin/env python3
"""Translate the hadith behind each dhikr into a readable language.

    ANTHROPIC_API_KEY=sk-ant-... python tool/translate_azkar_hadith.py ru
    ANTHROPIC_API_KEY=sk-ant-... python tool/translate_azkar_hadith.py en

Writes assets/azkar/hadith_<lang>.json, keyed by dhikr id:

    {"adhkar_30": "Абу Хурайра передал, что Пророк ... сказал: ...", ...}

The azkar data carries `hadithText` in Arabic only, so a reader who does not
read Arabic was shown a block of script they could not use. The app renders
this instead for every non-Arabic locale, marked as machine-translated, and
shows nothing at all where no translation exists.

English is a valid target here (unlike the duas, which already have one).
"""

import glob
import json
import os
import sys

import claude_translate

HERE = os.path.dirname(__file__)
AZKAR_DIR = os.path.join(HERE, "..", "assets", "azkar")

SYSTEM = """You translate hadith (narrations) from the Arabic.

Rules:
- Translate the whole narration into {language}, chain of narrators included, \
in the plain register a hadith collection uses.
- Keep "Allah" as the name of God, in {language}'s usual transliteration. \
Render the honorific after the Prophet's name the way {language} hadith \
collections do; do not drop it and do not invent extra ones.
- Translate only. No commentary, no grading, no explanation of the ruling.
- Keep the quoted speech quoted. Do not add or drop sentences.
- Reply with a JSON object mapping each given id to its translation, and \
nothing else."""


def load_hadiths():
    items = []
    for path in sorted(glob.glob(os.path.join(AZKAR_DIR, "*.json"))):
        if os.path.basename(path).startswith("hadith_"):
            continue  # an output of this script, not a source
        with open(path, encoding="utf-8") as handle:
            data = json.load(handle)
        for item in data["items"]:
            text = (item.get("hadithText") or "").strip()
            if text:
                items.append({"id": item["id"], "arabic": text})
    return items


def main():
    code = sys.argv[1] if len(sys.argv) > 1 else "ru"
    language = claude_translate.language_name(code)
    if code == "ar":
        sys.exit("Arabic is the source; nothing to translate.")
    claude_translate.run(
        load_hadiths(),
        os.path.join(AZKAR_DIR, "hadith_%s.json" % code),
        SYSTEM.format(language=language),
    )


if __name__ == "__main__":
    main()
