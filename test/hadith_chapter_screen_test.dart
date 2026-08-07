import 'dart:io';

import 'package:azkar_app/controllers/hadith_library_controller.dart';
import 'package:azkar_app/controllers/theme_controller.dart';
import 'package:azkar_app/data/hadith_store.dart';
import 'package:azkar_app/l10n/gen/app_localizations.dart';
import 'package:azkar_app/models/hadith.dart';
import 'package:azkar_app/screens/hadith_chapter_screen.dart';
import 'package:azkar_app/screens/hadith_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The sunnah.com-style read: opening a kitab puts you in the hadiths, with
/// the bab titles as headings between them, rather than in another list.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory documents;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    documents = await Directory.systemTemp.createTemp('hadith_chapter_test');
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

  test('a kitab reads as one ordered run of hadiths', () async {
    final library = HadithLibraryController();
    await library.load();
    final book = library.books.firstWhere((b) => b.slug == 'abu-dawud');
    expect(await library.ensureUnpacked(book), isTrue);

    final store = HadithStore();
    await store.open('abu-dawud');
    final chapters = await store.chapters();
    final prayer = chapters.firstWhere(
      (c) => c.titleEn.startsWith('Prayer (Kitab'),
    );

    final hadiths = await store.chapterHadiths(prayer.id);
    final subchapters = await store.subchapters(prayer.id);

    // The whole kitab, not one bab: reading it used to mean opening 93 pages.
    expect(hadiths.length, greaterThan(200));
    expect(subchapters.length, greaterThan(50));
    expect(hadiths.every((h) => h.chapterId == prayer.id), isTrue);

    // Every hadith belongs to a bab of this kitab, so a heading can be emitted
    // wherever the subchapter changes.
    final ids = {for (final s in subchapters) s.id};
    expect(hadiths.where((h) => !ids.contains(h.subchapterId)), isEmpty);

    await store.close();
  });

  testWidgets('the screen shows bab headings between the hadiths', (
    tester,
  ) async {
    final store = HadithStore();
    late final HadithChapter prayer;
    late final List<HadithSubchapter> subchapters;
    // Real file and database work: a testWidgets body runs on a fake clock,
    // which never lets it finish unless it is handed back to real time.
    await tester.runAsync(() async {
      final library = HadithLibraryController();
      await library.load();
      await library.ensureUnpacked(
        library.books.firstWhere((b) => b.slug == 'abu-dawud'),
      );
      await store.open('abu-dawud');
      final chapters = await store.chapters();
      prayer = chapters.firstWhere(
        (c) => c.titleEn.startsWith('Prayer (Kitab'),
      );
      subchapters = await store.subchapters(prayer.id);
    });

    await tester.pumpWidget(
      ChangeNotifierProvider<ThemeController>(
        create: (_) => ThemeController(),
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: HadithChapterScreen(store: store, chapter: prayer),
        ),
      ),
    );
    // The read is a real sqflite query, so it needs real time, not pumped time.
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
    }
    await tester.pump();

    expect(find.byType(HadithCard), findsWidgets);
    expect(find.text(subchapters.first.displayTitle), findsOneWidget);
    // And the index is reachable from the read.
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.runAsync(store.close);
  });
}
