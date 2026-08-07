#!/usr/bin/env python3
"""Fetch per-word Quran data from api.quran.com into assets/quran/words/NNN.json.

One file per surah, keyed by ayah number:

    {"1": [[tajweed, translit, gloss], ...], "2": [...]}

Word number (as used by QUL recitation segments) == index in the array + 1.

Only the tajweed-marked Arabic is stored; the plain Arabic is that string with
the <rule> tags stripped (see lib/utils/tajweed.dart). Storing one string keeps
the plain and tajweed renderings glyph-identical and the asset ~30% smaller.

Run once:  python tool/build_quran_words.py
"""

import json
import os
import sys
import time
import urllib.request

API = ("https://api.quran.com/api/v4/verses/by_chapter/{n}"
       "?words=true&word_fields=text_uthmani_tajweed"
       "&word_translation_language=en&per_page=300")  # 286 = longest surah

OUT_DIR = os.path.join(os.path.dirname(__file__), "..", "assets", "quran", "words")
EXPECTED_WORDS = 77429  # matches tohed's word_by_word count


def surah(n):
    """-> {ayah_number: [[tajweed, translit, gloss], ...]}"""
    req = urllib.request.Request(API.format(n=n),
                                 headers={"User-Agent": "azkar_app/build"})
    with urllib.request.urlopen(req, timeout=60) as r:
        data = json.load(r)

    if (data.get("pagination") or {}).get("next_page"):
        raise SystemExit(f"surah {n} paginated; raise per_page")

    out = {}
    for verse in data["verses"]:
        words = []
        for w in verse["words"]:
            if w.get("char_type_name") != "word":
                continue  # the end-of-ayah marker glyph
            if w["position"] != len(words) + 1:
                raise SystemExit(
                    f"{verse['verse_key']}: position {w['position']} "
                    f"!= {len(words) + 1}")
            words.append([
                w.get("text_uthmani_tajweed") or "",
                (w.get("transliteration") or {}).get("text") or "",
                (w.get("translation") or {}).get("text") or "",
            ])
        if not words:
            raise SystemExit(f"{verse['verse_key']} has no words")
        out[str(verse["verse_number"])] = words
    return out


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    total = 0
    for n in range(1, 115):
        data = surah(n)
        count = sum(len(v) for v in data.values())
        total += count
        path = os.path.join(OUT_DIR, f"{n:03d}.json")
        with open(path, "w", encoding="utf-8") as f:
            json.dump(data, f, ensure_ascii=False, separators=(",", ":"))
        print(f"{n:3d}  {len(data):3d} ayahs  {count:5d} words  "
              f"{os.path.getsize(path) / 1024:6.0f} KB", flush=True)
        time.sleep(0.3)

    size = sum(os.path.getsize(os.path.join(OUT_DIR, f))
               for f in os.listdir(OUT_DIR))
    print(f"\ntotal {total} words, {size / 1048576:.1f} MB")
    if total != EXPECTED_WORDS:
        print(f"WARNING: expected {EXPECTED_WORDS} words, got {total}",
              file=sys.stderr)


if __name__ == "__main__":
    main()
