#!/usr/bin/env python3
"""Fold assets/quran/words/*.json into one searchable text file.

    assets/quran/search_index.json
    {"2:255": ["الله لا اله الا هو ...", "Allah there is no deity except Him ..."]}

Arabic is the tajweed markup stripped; the second string is the per-word
English glosses joined. That is what an offline ayah search can match against:
the words files already carry both, but as 114 files of 5.8 MB with markup and
transliteration the app does not need for searching.

No normalisation happens here on purpose -- the app folds these strings with
lib/utils/search_text.dart at load time, so there is exactly one definition of
"the same word" and it cannot drift from what the search box does.

Run after tool/build_quran_words.py:  python tool/build_quran_search_index.py
"""

import json
import os
import re

HERE = os.path.dirname(__file__)
WORDS_DIR = os.path.join(HERE, "..", "assets", "quran", "words")
OUT = os.path.join(HERE, "..", "assets", "quran", "search_index.json")

RULE_TAG = re.compile(r"</?rule[^>]*>")

# The word-by-word data ends each ayah with the ayah-number glyph, whose gloss
# is the verse number. Nothing to search for.
AYAH_MARK = re.compile(r"[۝٠-٩]+$")


def main() -> None:
    index = {}
    for surah in range(1, 115):
        path = os.path.join(WORDS_DIR, "%03d.json" % surah)
        with open(path, encoding="utf-8") as handle:
            ayahs = json.load(handle)
        for ayah, words in ayahs.items():
            arabic, gloss = [], []
            for word in words:
                plain = RULE_TAG.sub("", word[0]).strip()
                if not plain or AYAH_MARK.fullmatch(plain):
                    continue
                arabic.append(plain)
                if len(word) > 2 and word[2]:
                    gloss.append(word[2])
            index["%d:%s" % (surah, ayah)] = [" ".join(arabic), " ".join(gloss)]

    with open(OUT, "w", encoding="utf-8") as handle:
        json.dump(index, handle, ensure_ascii=False, separators=(",", ":"))

    print("%d ayahs -> %s (%.1f MB)"
          % (len(index), OUT, os.path.getsize(OUT) / 1e6))


if __name__ == "__main__":
    main()
