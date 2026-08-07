#!/usr/bin/env python3
"""Split the tohed export into one gzipped SQLite file per hadith book.

    python tool/build_hadith_books.py "<path>/tohed_english.db" build/hadith

Writes <out_dir>/<slug>.db.gz for each of the 39 books plus
assets/hadith/books.json (the manifest the app bundles). Upload the .db.gz
files and books.json to the GitHub release named in
lib/controllers/hadith_library_controller.dart.

The 39 books hold 162 MB of plain text, which is far too much to bundle, so the
app ships the manifest only and downloads books on demand.

Dropped columns: arabic_html, english_html (the app renders no HTML), fixed_no,
tarqeem2, url, grade_zubair, hawashi_*. That roughly halves each file.
"""

import gzip
import hashlib
import json
import os
import shutil
import sqlite3
import sys

SCHEMA = """
CREATE TABLE chapters (
  chapter_id INTEGER PRIMARY KEY, seq INTEGER, number TEXT,
  title_en TEXT, title_ar TEXT);
CREATE TABLE subchapters (
  subchapter_id INTEGER PRIMARY KEY, chapter_id INTEGER, seq INTEGER,
  number TEXT, title_en TEXT, title_ar TEXT, detail_en TEXT);
CREATE TABLE hadith (
  hadith_id INTEGER PRIMARY KEY, chapter_id INTEGER, subchapter_id INTEGER,
  seq INTEGER, number TEXT, hadith_number TEXT, arabic TEXT, english TEXT,
  grade_general TEXT, grade_albani TEXT, reference TEXT, takhreej TEXT);
CREATE TABLE wazahat (hadith_number TEXT, title TEXT, text TEXT);
"""

INDEXES = """
CREATE INDEX i_sub ON subchapters(chapter_id);
CREATE INDEX i_had ON hadith(subchapter_id, seq);
CREATE INDEX i_waz ON wazahat(hadith_number);
"""


def columns(conn, table):
    return [r[1] for r in conn.execute(f"PRAGMA table_info({table})")]


def pick(available, *names):
    """First of *names present in `available`, else a NULL literal."""
    for n in names:
        if n in available:
            return f"s.{n}"
    return "NULL"


def build_book(src_path, book_id, slug, out_dir):
    db_path = os.path.join(out_dir, f"{slug}.db")
    for stale in (db_path, db_path + ".gz"):
        if os.path.exists(stale):
            os.remove(stale)

    out = sqlite3.connect(db_path)
    out.executescript(SCHEMA)
    out.execute("ATTACH DATABASE ? AS src", (src_path,))

    src = sqlite3.connect(src_path)
    ch, sub, had, waz = (columns(src, t) for t in
                         ("chapters", "subchapters", "hadith", "wazahat"))
    src.close()

    out.execute(f"""
      INSERT INTO chapters
      SELECT s.chapter_id, {pick(ch, 'seq')}, {pick(ch, 'number')},
             {pick(ch, 'title_en', 'name_en')}, {pick(ch, 'title_ar', 'name_ar')}
      FROM src.chapters s WHERE s.book_id = ?""", (book_id,))

    out.execute(f"""
      INSERT INTO subchapters
      SELECT s.subchapter_id, s.chapter_id, {pick(sub, 'seq')},
             {pick(sub, 'number')}, {pick(sub, 'title_en', 'name_en')},
             {pick(sub, 'title_ar', 'name_ar')}, {pick(sub, 'detail_en')}
      FROM src.subchapters s WHERE s.book_id = ?""", (book_id,))

    out.execute(f"""
      INSERT INTO hadith
      SELECT s.hadith_id, s.chapter_id, s.subchapter_id, s.seq, s.number,
             s.hadith_number, s.arabic, s.english, {pick(had, 'grade_general')},
             {pick(had, 'grade_albani')}, {pick(had, 'reference')},
             {pick(had, 'takhreej')}
      FROM src.hadith s WHERE s.book_id = ?""", (book_id,))

    # wazahat joins hadith.hadith_number, NOT hadith.number -- see the dataset
    # README. Getting this wrong silently shows the wrong explanations.
    out.execute(f"""
      INSERT INTO wazahat
      SELECT s.hadith_number, {pick(waz, 'title', 'title_en')},
             {pick(waz, 'text', 'text_en')}
      FROM src.wazahat s WHERE s.book_id = ?""", (book_id,))

    out.executescript(INDEXES)
    out.commit()
    counts = {t: out.execute(f"SELECT count(*) FROM {t}").fetchone()[0]
              for t in ("chapters", "subchapters", "hadith", "wazahat")}
    out.execute("DETACH DATABASE src")
    out.execute("VACUUM")
    out.close()

    gz_path = db_path + ".gz"
    with open(db_path, "rb") as f_in, gzip.open(gz_path, "wb", 9) as f_out:
        shutil.copyfileobj(f_in, f_out, 1 << 20)
    os.remove(db_path)

    digest = hashlib.sha256()
    with open(gz_path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            digest.update(chunk)
    return counts, os.path.getsize(gz_path), digest.hexdigest()


def write_sources(assets_dir, manifest, total_bytes):
    """Provenance + attribution, mirroring assets/azkar/SOURCES.md.

    The dataset asks that Tohed be credited in the app and that the
    translator/muhaqqiq names stay attached to their gradings.
    """
    lines = [
        "# Hadith sources",
        "",
        "All hadith text, chapter titles, gradings and explanations come from",
        "**Tohed** (<https://tohed.com> / <https://en.tohed.com>), published to",
        "spread Islamic knowledge. Credit Tohed as the source, and keep the",
        "translator/muhaqqiq names attached to their gradings.",
        "",
        "Generated by `tool/build_hadith_books.py`. Each book is published as a",
        "gzipped SQLite file and downloaded on demand; only `books.json` ships",
        "inside the app.",
        "",
        f"{len(manifest)} books, {total_bytes / 1048576:.0f} MB gzipped total.",
        "",
        "Known gaps in the upstream data, not export errors:",
        "",
        "* Mukhtasar Sahih Bukhari and Mukhtasar Sahih Muslim have no Arabic",
        "  text -- they are abridgements held in translation only. ~658 further",
        "  hadith across other books also lack Arabic (2.9% overall).",
        "* Musnad Imam Shafi'i is present but not yet published on en.tohed.com.",
        "",
        "| Slug | Book | Author | Hadith | Download |",
        "|------|------|--------|-------:|---------:|",
    ]
    for book in manifest:
        lines.append(
            f"| `{book['slug']}` | {book['nameEn']} | {book['authorEn']} | "
            f"{book['hadithCount']} | {book['bytes'] / 1048576:.1f} MB |")
    with open(os.path.join(assets_dir, "SOURCES.md"), "w",
              encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    src_path, out_dir = os.path.abspath(sys.argv[1]), sys.argv[2]
    os.makedirs(out_dir, exist_ok=True)

    src = sqlite3.connect(src_path)
    books = src.execute(
        "SELECT book_id, slug, name_en, name_ar, author_en, hadith_count,"
        " chapter_count FROM books ORDER BY book_id").fetchall()
    src.close()

    manifest, total = [], 0
    for book_id, slug, name_en, name_ar, author_en, h_count, c_count in books:
        counts, size, sha = build_book(src_path, book_id, slug, out_dir)
        total += size
        manifest.append({
            "slug": slug,
            "nameEn": name_en,
            "nameAr": name_ar,
            "authorEn": author_en,
            "hadithCount": counts["hadith"],
            "chapterCount": counts["chapters"],
            "bytes": size,
            "sha": sha,
        })
        note = ""
        if counts["hadith"] != h_count:
            note = f"  (manifest {counts['hadith']} vs books.hadith_count {h_count})"
        print(f"{slug:32} {counts['hadith']:6d} hadith  "
              f"{counts['wazahat']:6d} notes  {size / 1048576:6.1f} MB{note}",
              flush=True)

    assets = os.path.join(os.path.dirname(__file__), "..", "assets", "hadith")
    os.makedirs(assets, exist_ok=True)
    out_manifest = os.path.join(assets, "books.json")
    with open(out_manifest, "w", encoding="utf-8") as f:
        json.dump({"version": 1, "books": manifest}, f, ensure_ascii=False,
                  indent=1)
    shutil.copy(out_manifest, os.path.join(out_dir, "books.json"))
    write_sources(assets, manifest, total)

    print(f"\n{len(manifest)} books, {total / 1048576:.0f} MB total to upload")
    print(f"manifest -> {out_manifest}")


if __name__ == "__main__":
    main()
