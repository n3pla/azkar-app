import 'dart:io';

import 'package:azkar_app/controllers/hadith_library_controller.dart';
import 'package:azkar_app/data/hadith_store.dart';
import 'package:azkar_app/models/hadith.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Exercises the path that replaced downloading: a pack bundled as an asset,
/// gunzipped onto storage the first time its book is opened.
///
/// Worth a test because nothing else covers it -- it only runs on a device,
/// and if it silently produced a truncated file the failure would surface much
/// later as a corrupt database.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory documents;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    documents = await Directory.systemTemp.createTemp('hadith_unpack_test');

    // path_provider has no implementation under `flutter test`; point it at a
    // scratch directory so HadithStore.bookFile resolves.
    TestDefaultBinaryMessengerBinding
        .instance
        .defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => documents.path,
        );
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    if (documents.existsSync()) await documents.delete(recursive: true);
  });

  /// The smallest collection, so the test stays quick.
  Future<HadithBook> smallestBook(HadithLibraryController library) async {
    final books = [...library.books]..sort((a, b) => a.bytes.compareTo(b.bytes));
    return books.first;
  }

  test('a bundled pack unpacks into a readable SQLite file', () async {
    final library = HadithLibraryController();
    await library.load();
    expect(library.books, hasLength(39));

    final book = await smallestBook(library);
    expect(library.isUnpacked(book.slug), isFalse);

    expect(await library.ensureUnpacked(book), isTrue, reason: library.errorFor(book.slug));
    expect(library.isUnpacked(book.slug), isTrue);
    expect(library.errorFor(book.slug), isNull);

    final file = await HadithStore.bookFile(book.slug);
    expect(file.existsSync(), isTrue);

    // Every SQLite database opens with this 16-byte NUL-terminated string; a
    // truncated or still-gzipped file would not.
    final header = file.readAsBytesSync().sublist(0, 16);
    expect(String.fromCharCodes(header), 'SQLite format 3\x00');

    // Expanded, so comfortably larger than the gzipped pack it came from.
    expect(file.lengthSync(), greaterThan(book.bytes));

    // No leftover scratch file.
    expect(File('${file.path}.tmp').existsSync(), isFalse);
  });

  test('a second open reuses the unpacked copy', () async {
    final library = HadithLibraryController();
    await library.load();
    final book = await smallestBook(library);

    await library.ensureUnpacked(book);
    final file = await HadithStore.bookFile(book.slug);
    final firstModified = file.lastModifiedSync();

    expect(await library.ensureUnpacked(book), isTrue);
    expect(
      file.lastModifiedSync(),
      firstModified,
      reason: 'the book was unpacked again instead of being reused',
    );
  });

  test('evict frees the copy but the book stays available', () async {
    final library = HadithLibraryController();
    await library.load();
    final book = await smallestBook(library);

    await library.ensureUnpacked(book);
    await library.evict(book.slug);

    expect((await HadithStore.bookFile(book.slug)).existsSync(), isFalse);
    expect(library.isUnpacked(book.slug), isFalse);
    // Still listed -- eviction reclaims disk, it does not remove the book.
    expect(library.books.map((b) => b.slug), contains(book.slug));

    expect(await library.ensureUnpacked(book), isTrue);
    expect((await HadithStore.bookFile(book.slug)).existsSync(), isTrue);
  });

  test('a pack revised by an app update replaces the stale copy', () async {
    final library = HadithLibraryController();
    await library.load();
    final book = await smallestBook(library);
    await library.ensureUnpacked(book);

    // Same slug, different sha: what shipping new text looks like to the app.
    final revised = HadithBook(
      slug: book.slug,
      nameEn: book.nameEn,
      nameAr: book.nameAr,
      authorEn: book.authorEn,
      hadithCount: book.hadithCount,
      chapterCount: book.chapterCount,
      bytes: book.bytes,
      sha: 'f' * 64,
    );

    final file = await HadithStore.bookFile(book.slug);
    file.writeAsStringSync('stale');

    expect(await library.ensureUnpacked(revised), isTrue);
    expect(file.lengthSync(), greaterThan(book.bytes));
  });
}
