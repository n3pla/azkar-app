import 'dart:convert';
import 'dart:io';

import 'package:azkar_app/models/hadith.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards assets/hadith/books.json, produced by tool/build_hadith_books.py,
/// and the packs bundled alongside it by tool/fetch_hadith_packs.py.
///
/// The manifest's `bytes`/`sha` describe the gzipped pack, and the app
/// re-unpacks a book whenever its sha changes -- so a wrong value here either
/// wedges a book on a stale copy or makes it unpack on every open.
void main() {
  late List<HadithBook> books;

  setUpAll(() {
    final json =
        jsonDecode(File('assets/hadith/books.json').readAsStringSync())
            as Map<String, dynamic>;
    books = [
      for (final b in json['books'] as List)
        HadithBook.fromJson(b as Map<String, dynamic>),
    ];
  });

  test('lists all 39 collections with unique slugs', () {
    expect(books, hasLength(39));
    expect(books.map((b) => b.slug).toSet(), hasLength(39));
  });

  test('every book has a name, a size and a sha256', () {
    for (final book in books) {
      expect(book.nameEn, isNotEmpty, reason: book.slug);
      expect(book.nameAr, isNotEmpty, reason: book.slug);
      expect(book.hadithCount, greaterThan(0), reason: book.slug);
      expect(book.bytes, greaterThan(0), reason: book.slug);
      expect(book.sha, hasLength(64), reason: book.slug);
      expect(
        RegExp(r'^[0-9a-f]{64}$').hasMatch(book.sha),
        isTrue,
        reason: book.slug,
      );
    }
  });

  test('counts match the published dataset', () {
    int countOf(String slug) =>
        books.firstWhere((b) => b.slug == slug).hadithCount;

    expect(countOf('bukhari'), 8934);
    expect(countOf('muslim'), 7596);
    expect(countOf('musnad-ahmad'), 27876);
    expect(countOf('musannaf-ibn-abi-shaybah'), 40758);
    expect(books.fold<int>(0, (sum, b) => sum + b.hadithCount), 178167);
  });

  test('the manifest stays small enough to bundle', () {
    final size = File('assets/hadith/books.json').lengthSync();
    expect(size, lessThan(64 * 1024));
  });

  // The library reads offline because every pack ships inside the app. A book
  // listed without a pack beside it becomes a row that opens to an error, and
  // only on a device -- so it gets caught here instead.
  group('bundled packs', () {
    File packOf(HadithBook book) =>
        File('assets/hadith/packs/${book.slug}.db.gz');

    test('every collection has a pack', () {
      final missing = [
        for (final book in books)
          if (!packOf(book).existsSync()) book.slug,
      ];
      expect(
        missing,
        isEmpty,
        reason: 'run tool/fetch_hadith_packs.py to fetch: $missing',
      );
    });

    test('every pack matches the manifest size and sha256', () {
      for (final book in books) {
        final bytes = packOf(book).readAsBytesSync();
        expect(bytes.length, book.bytes, reason: '${book.slug} size');
        expect(
          sha256.convert(bytes).toString(),
          book.sha,
          reason: '${book.slug} sha256',
        );
      }
    });

    test('no pack ships that the manifest does not list', () {
      final slugs = books.map((b) => b.slug).toSet();
      final orphans = Directory('assets/hadith/packs')
          .listSync()
          .map((e) => e.path.split(RegExp(r'[/\\]')).last)
          .where((name) => name.endsWith('.db.gz'))
          .map((name) => name.substring(0, name.length - '.db.gz'.length))
          .where((slug) => !slugs.contains(slug))
          .toList();
      expect(orphans, isEmpty, reason: 'unlisted packs only bloat the app');
    });

    test('the packs directory is declared as an asset', () {
      expect(
        File('pubspec.yaml').readAsStringSync(),
        contains('assets/hadith/packs/'),
      );
    });
  });
}
