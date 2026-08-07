# Content packs (hadith books)

The 39 hadith collections hold 162 MB of text and cannot be bundled (Play caps
the base install around 150 MB). So the app ships only the 39-book manifest
(~20 KB) and downloads a book when the user taps it.

The packs are published: `kHadithPackBaseUrl` in
`lib/controllers/hadith_library_controller.dart` points at the `hadith-v1`
release on `n3pla/azkar-app`, which serves all 39 books plus `books.json` with
range support. Steps 1 and 3 are only for rebuilding or republishing.

## 1. Build the packs

From the repo root, pointing at the tohed export:

```sh
python tool/build_hadith_books.py "<path>/tohed_english.db" build/hadith_packs
```

This writes to `build/hadith_packs/`:

| File | Size |
|------|-----:|
| `<slug>.db.gz` × 39 | 74 MB total (largest: `musnad-ahmad` 9.6 MB, `bukhari` 9.3 MB) |
| `books.json` | 20 KB |

It also refreshes the two files the app bundles: `assets/hadith/books.json`
(the manifest) and `assets/hadith/SOURCES.md` (provenance and attribution).

Note the packs gunzip on device: Bukhari is 9.3 MB to download but 40 MB
stored. The size shown in the app is the download size.

## 2. Check it

```sh
flutter test test/hadith_manifest_test.dart
```

Asserts 39 books, unique slugs, a real sha256 on each, and that the per-book
counts still match the published dataset (178,167 hadith in total).

## 3. Publish and point the app at it

Upload every file in `build/hadith_packs/` — including `books.json` — to one
GitHub release, then set the base URL:

```dart
// lib/controllers/hadith_library_controller.dart
const kHadithPackBaseUrl =
    'https://github.com/<you>/<repo>/releases/download/hadith-v1/';
```

The app resolves `<base><slug>.db.gz` and `<base>books.json`. GitHub release
assets are served with range support, which is what makes an interrupted
download resume instead of restarting.

## Publishing an update

Re-run the build, upload to a **new** release tag, bump the URL. Because each
book's `sha` in `books.json` changes, anyone holding the old copy sees an
update button rather than a silent mismatch.

`books.json` is fetched from the release at startup and falls back to the
bundled copy, so books added after an app build still appear without shipping
a new binary.

## Attribution

The dataset is from **Tohed** (<https://en.tohed.com>) and asks to be credited
in the app, with translator/muhaqqiq names kept attached to their gradings.
The credit line renders at the foot of the hadith library screen
(`hadithAttribution`); `assets/hadith/SOURCES.md` carries the full record.
