"""Download every hadith pack listed in assets/hadith/books.json into
assets/hadith/packs/, so the collections ship with the app instead of being
fetched on demand.

The app bundles these and unpacks a book the first time it is opened, so the
whole library works on a device that has never had a network connection.

Each file is verified against the manifest's size and sha256 (both of which
describe the *gzipped* pack, per tool/build_hadith_books.py). Re-run after
rebuilding the release; already-correct files are skipped.

    python tool/fetch_hadith_packs.py
"""

import hashlib
import json
import os
import sys
import urllib.request

BASE = "https://github.com/n3pla/azkar-app/releases/download/hadith-v1/"
ASSETS = os.path.join(os.path.dirname(__file__), "..", "assets", "hadith")
PACKS = os.path.join(ASSETS, "packs")


def sha256(path):
    digest = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def verified(path, book):
    return (
        os.path.exists(path)
        and os.path.getsize(path) == book["bytes"]
        and sha256(path) == book["sha"]
    )


def main():
    with open(os.path.join(ASSETS, "books.json"), encoding="utf-8") as f:
        books = json.load(f)["books"]
    os.makedirs(PACKS, exist_ok=True)

    total = sum(b["bytes"] for b in books)
    print(f"{len(books)} books, {total / 1048576:.1f} MB gzipped")

    failed = []
    for i, book in enumerate(books, 1):
        slug = book["slug"]
        path = os.path.join(PACKS, f"{slug}.db.gz")
        label = f"[{i:2d}/{len(books)}] {slug}"

        if verified(path, book):
            print(f"{label} ok (cached)")
            continue

        try:
            urllib.request.urlretrieve(BASE + f"{slug}.db.gz", path)
        except Exception as e:  # noqa: BLE001 - report and keep going
            print(f"{label} DOWNLOAD FAILED: {e}")
            failed.append(slug)
            continue

        size = os.path.getsize(path)
        if size != book["bytes"]:
            print(f"{label} SIZE MISMATCH: got {size}, want {book['bytes']}")
            failed.append(slug)
        elif (got := sha256(path)) != book["sha"]:
            print(f"{label} SHA MISMATCH: got {got[:16]}..., want {book['sha'][:16]}...")
            failed.append(slug)
        else:
            print(f"{label} ok ({size / 1048576:.1f} MB)")

    if failed:
        print(f"\n{len(failed)} failed: {', '.join(failed)}")
        return 1
    print(f"\nall {len(books)} packs verified in assets/hadith/packs/")
    return 0


if __name__ == "__main__":
    sys.exit(main())
