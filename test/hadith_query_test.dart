import 'dart:io';

import 'package:azkar_app/controllers/hadith_library_controller.dart';
import 'package:azkar_app/data/hadith_store.dart';
import 'package:azkar_app/screens/duas_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The offline proof for the Books tab and the Dua section: a pack that ships
/// inside the app bundle is unpacked and *queried*, with no network of any
/// kind. hadith_unpack_test.dart only checks the file is a well-formed SQLite
/// database; this reads real rows out of it.
///
/// Runs on desktop through sqflite_common_ffi (sqflite itself is
/// Android/iOS-only), which is why it is a separate file.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory documents;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    documents = await Directory.systemTemp.createTemp('hadith_query_test');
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

  Future<HadithStore> openBook(String slug) async {
    final library = HadithLibraryController();
    await library.load();
    final book = library.books.firstWhere((b) => b.slug == slug);
    expect(
      await library.ensureUnpacked(book),
      isTrue,
      reason: library.errorFor(slug),
    );
    final store = HadithStore();
    await store.open(slug);
    return store;
  }

  test('the Hisnul Muslim pack yields dua occasions and their duas', () async {
    final store = await openBook(DuasScreen.slug);
    addTearDown(store.close);

    final chapters = await store.chapters();
    expect(chapters, isNotEmpty);

    final occasions = [
      for (final chapter in chapters) ...await store.subchapters(chapter.id),
    ];
    // The occasion list the Dua screen shows: waking, travel, the home, and
    // ~130 more.
    expect(occasions.length, greaterThan(100));
    final titles = occasions.map((o) => o.titleEn.toLowerCase()).toList();
    expect(titles.any((t) => t.contains('waking')), isTrue);
    expect(titles.any((t) => t.contains('travel')), isTrue);
    expect(titles.any((t) => t.contains('home')), isTrue);

    // Every occasion the screen lists must actually open onto something.
    var withDuas = 0;
    for (final occasion in occasions) {
      if ((await store.hadiths(occasion.id)).isNotEmpty) withDuas++;
    }
    expect(withDuas, occasions.length);

    final first = await store.hadiths(occasions.first.id);
    expect(first.first.arabic, isNotEmpty);
    expect(first.first.english, isNotEmpty);
  });

  test('a hadith collection is browsable and searchable offline', () async {
    // Bulugh al-Maram: small enough to unpack quickly, structured like the
    // big collections.
    final store = await openBook('bulugh-al-maram');
    addTearDown(store.close);

    final chapters = await store.chapters();
    expect(chapters, isNotEmpty);

    final subchapters = await store.subchapters(chapters.first.id);
    expect(subchapters, isNotEmpty);

    final hadiths = await store.hadiths(subchapters.first.id);
    expect(hadiths, isNotEmpty);
    expect(hadiths.first.arabic, isNotEmpty);

    expect(await store.search('prayer'), isNotEmpty);
    expect(await store.search('zzzznotaword'), isEmpty);
  });

  test('every one of the 39 packs unpacks and answers a query', () async {
    // The reason this exists: "Couldn't open this book" on a device says
    // nothing about *which* stage failed, and a single bad pack would only
    // ever be found by opening that exact book by hand. This opens all of
    // them.
    final library = HadithLibraryController();
    await library.load();
    expect(library.books, hasLength(39));

    final failures = <String>[];
    for (final book in library.books) {
      try {
        if (!await library.ensureUnpacked(book)) {
          failures.add('${book.slug}: unpack failed -- '
              '${library.errorFor(book.slug)}');
          continue;
        }
        final store = HadithStore();
        await store.open(book.slug);
        final chapters = await store.chapters();
        if (chapters.isEmpty) {
          failures.add('${book.slug}: no chapters');
        } else {
          // Walk one chapter down to an actual hadith: an empty book that
          // still lists chapters is just as broken from the reader's side.
          var found = false;
          for (final chapter in chapters) {
            for (final sub in await store.subchapters(chapter.id)) {
              if ((await store.hadiths(sub.id)).isNotEmpty) {
                found = true;
                break;
              }
            }
            if (found) break;
          }
          if (!found) failures.add('${book.slug}: no readable hadith');
        }
        await store.close();
        // Reclaim the space: 39 books expand to ~162 MB.
        await library.evict(book.slug);
      } catch (e) {
        failures.add('${book.slug}: $e');
      }
    }

    expect(failures, isEmpty, reason: failures.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 10)));
}
