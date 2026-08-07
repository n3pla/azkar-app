import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:azkar_app/controllers/hadith_library_controller.dart';
import 'package:azkar_app/controllers/locale_controller.dart';
import 'package:azkar_app/controllers/prayer_settings_controller.dart';
import 'package:azkar_app/controllers/quran_bookmarks_controller.dart';
import 'package:azkar_app/controllers/quran_settings_controller.dart';
import 'package:azkar_app/controllers/theme_controller.dart';
import 'package:azkar_app/data/hadith_store.dart';
import 'package:azkar_app/models/hadith.dart';
import 'package:azkar_app/l10n/gen/app_localizations.dart';
import 'package:azkar_app/models/quran.dart';
import 'package:azkar_app/screens/duas_screen.dart';
import 'package:azkar_app/screens/hadith_book_screen.dart';
import 'package:azkar_app/screens/hadith_chapter_screen.dart';
import 'package:azkar_app/screens/quran_reader_screen.dart';
import 'package:azkar_app/screens/quran_screen.dart';
import 'package:azkar_app/screens/settings_screen.dart';
import 'package:azkar_app/screens/tasbih_screen.dart';
import 'package:azkar_app/services/quran_audio_service.dart';
import 'package:azkar_app/theme/sky_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Renders the screens this pass changed to PNGs so they can be *looked at*.
///
/// Not a golden test: nothing here asserts pixels, it writes images to
/// `.screenshots/` for review. It lives outside `test/` so a plain
/// `flutter test` does not run it -- it builds the real reader, whose audio
/// player has no desktop test backend. Run it deliberately:
///
///     flutter test test_tool/verify_screens_test.dart
const _outDir = '.screenshots';

const _yusuf = Surah(
  number: 12,
  nameArabic: 'يوسف',
  nameSimple: 'Yusuf',
  nameTranslated: 'Joseph',
  versesCount: 111,
  revelationPlace: 'makkah',
);

Future<void> _loadFont(String family, String path) async {
  final bytes = File(path).readAsBytesSync();
  await (FontLoader(
    family,
  )..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
}

Future<void> _shoot(WidgetTester tester, Finder finder, String name) async {
  final element = finder.evaluate().single;
  final boundary = element.renderObject! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File(
      '$_outDir/$name.png',
    ).writeAsBytesSync(data!.buffer.asUint8List(), flush: true);
  });
}

/// The reader builds a QuranAudioService, whose per-player event channel gets
/// a random name that no mock handler can be registered for. Nothing here is
/// testing playback, so drop those.
void _ignoreAudioPluginNoise(WidgetTester tester) {
  while (true) {
    final error = tester.takeException();
    if (error == null) break;
    if (!'$error'.contains('MissingPluginException')) throw error as Object;
  }
}

/// Wraps [child] so [_shoot] has a boundary to capture, with every provider
/// the reworked screens read.
Widget _app(Widget child, {ThemeController? theme, Locale? locale}) =>
    // The boundary wraps the whole app, not just `home`: a bottom sheet lives
    // in the Navigator's overlay, and a boundary under it would photograph the
    // screen with the sheet missing.
    RepaintBoundary(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeController>.value(
            value: theme ?? ThemeController(),
          ),
          ChangeNotifierProvider(
            create: (_) => HadithLibraryController()..load(),
          ),
          ChangeNotifierProvider(
            create: (_) => QuranSettingsController()..load(),
          ),
          ChangeNotifierProvider(
            create: (_) => QuranBookmarksController()..load(),
          ),
          ChangeNotifierProvider(
            create: (_) => PrayerSettingsController()..load(),
          ),
          ChangeNotifierProvider(create: (_) => LocaleController()..load()),
          ChangeNotifierProvider(create: (_) => QuranAudioService()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData.dark().copyWith(
            textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Inter'),
          ),
          home: child,
        ),
      ),
    );

/// Surah 23 and 12, cached the way [QuranService] caches them, so the reader
/// renders real verses with no network.
Map<String, Object> _quranPrefs({int translationId = 20}) {
  List<Map<String, Object>> ayahs(
    int surah,
    List<(int, String, String)> rows,
  ) => [
    for (final (n, arabic, translation) in rows)
      {
        'surah_number': surah,
        'verse_number': n,
        'verse_key': '$surah:$n',
        'text_uthmani': arabic,
        'translation': translation,
      },
  ];

  return {
    'flutter.quran_chapters_cache_en': jsonEncode([
      {
        'id': 23,
        'name_arabic': 'المؤمنون',
        'name_simple': "Al-Mu'minun",
        'translated_name': {'name': 'The Believers'},
        'verses_count': 118,
        'revelation_place': 'makkah',
      },
      {
        'id': 36,
        'name_arabic': 'يس',
        'name_simple': 'Ya-Sin',
        'translated_name': {'name': 'Ya Sin'},
        'verses_count': 83,
        'revelation_place': 'makkah',
      },
      {
        'id': 12,
        'name_arabic': 'يوسف',
        'name_simple': 'Yusuf',
        'translated_name': {'name': 'Joseph'},
        'verses_count': 111,
        'revelation_place': 'makkah',
      },
    ]),
    'flutter.quran_chapter_cache_12_$translationId': jsonEncode(
      ayahs(12, [
        (
          2,
          'إِنَّآ أَنزَلْنَٰهُ قُرْءَٰنًا عَرَبِيًّا لَّعَلَّكُمْ تَعْقِلُونَ',
          translationId == 45
              ? 'Воистину, Мы ниспослали его в виде Корана на арабском языке, чтобы вы могли уразуметь.'
              : 'Indeed, We have sent it down as an Arabic Qur’an that you might understand.',
        ),
        (
          3,
          'نَحْنُ نَقُصُّ عَلَيْكَ أَحْسَنَ ٱلْقَصَصِ بِمَآ أَوْحَيْنَآ إِلَيْكَ هَٰذَا ٱلْقُرْءَانَ وَإِن كُنتَ مِن قَبْلِهِۦ لَمِنَ ٱلْغَٰفِلِينَ',
          translationId == 45
              ? 'Мы рассказываем тебе самое прекрасное повествование, внушая тебе в откровении этот Коран.'
              : 'We relate to you the best of stories in what We have revealed to you of this Qur’an.',
        ),
      ]),
    ),
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory documents;

  setUpAll(() async {
    Directory(_outDir).createSync(recursive: true);
    await _loadFont('Inter', 'assets/fonts/Inter-Regular.ttf');
    await _loadFont(
      'Noto Naskh Arabic',
      'assets/fonts/NotoNaskhArabic-Regular.ttf',
    );
    await _loadFont('Uthmanic Hafs', 'assets/fonts/UthmanicHafs.ttf');
    await _loadFont('DM Mono', 'assets/fonts/DMMono-Regular.ttf');
    await _loadFont('Amiri', 'assets/fonts/Amiri-Regular.ttf');
    // Without this every IconButton renders as an empty box.
    final icons = Directory(
      '${File(Platform.resolvedExecutable).parent.parent.path}'
      '/cache/artifacts/material_fonts',
    );
    if (icons.existsSync()) {
      final file = icons
          .listSync()
          .whereType<File>()
          .where((f) => f.path.contains('MaterialIcons'))
          .firstOrNull;
      if (file != null) await _loadFont('MaterialIcons', file.path);
    }
  });

  /// audioplayers has no desktop implementation under flutter_test, and the
  /// reader creates a player as soon as it is built.
  void stubAudioPlayers() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final channel in [
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global',
    ]) {
      messenger.setMockMethodCallHandler(
        MethodChannel(channel),
        (call) async => null,
      );
      messenger.setMockStreamHandler(
        EventChannel('$channel/events'),
        MockStreamHandler.inline(onListen: (_, _) {}),
      );
    }
  }

  setUp(() async {
    stubAudioPlayers();
    documents = await Directory.systemTemp.createTemp('screens_tool');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => documents.path,
        );
  });

  /// pumpAndSettle runs on the fake clock, which never lets a real sqflite
  /// query or a gzip expansion finish. This alternates frames with real time.
  Future<void> settleReal(WidgetTester tester, {int rounds = 12}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
    }
    await tester.pump();
  }

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<ThemeController> flatTheme() async {
    final theme = ThemeController();
    await theme.setBackground(AppBackground.plum);
    return theme;
  }

  testWidgets('quran search finds a surah by a loose spelling', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues(_quranPrefs());
    await tester.pumpWidget(
      _app(const QuranScreen(), theme: await flatTheme()),
    );
    await tester.pumpAndSettle();
    await _shoot(tester, find.byType(RepaintBoundary).first, '01_quran_index');

    await tester.enterText(find.byType(TextField), 'mumineen');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await _shoot(
      tester,
      find.byType(RepaintBoundary).first,
      '02_quran_search_mumineen',
    );

    // The ayah hits themselves are proved by quran_search_index_test.dart:
    // the index is parsed in an isolate, which a widget test's fake clock
    // cannot drive, so this shot only covers the surah half of the results.
    await tester.enterText(find.byType(TextField), 'yaseen');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await _shoot(
      tester,
      find.byType(RepaintBoundary).first,
      '03_quran_search_yaseen',
    );
  });

  testWidgets('reader: tajweed colours and the legend sheet', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({
      ..._quranPrefs(),
      'flutter.quran_tajweed': true,
    });
    await tester.pumpWidget(
      _app(QuranReaderScreen(surah: _yusuf), theme: await flatTheme()),
    );
    await tester.pumpAndSettle();
    await _shoot(
      tester,
      find.byType(RepaintBoundary).first,
      '04_reader_tajweed',
    );

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();
    await _shoot(
      tester,
      find.byType(RepaintBoundary).first,
      '05_tajweed_legend',
    );
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.text_fields));
    await tester.pumpAndSettle();
    await _shoot(
      tester,
      find.byType(RepaintBoundary).first,
      '06_typography_sheet',
    );
    _ignoreAudioPluginNoise(tester);
  });

  testWidgets('reader in Russian', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({
      ..._quranPrefs(translationId: 45),
      'flutter.quran_translation_id': 45,
      'flutter.quran_translation_label': 'Russian · Elmir Kuliev',
    });
    await tester.pumpWidget(
      _app(
        QuranReaderScreen(surah: _yusuf),
        theme: await flatTheme(),
        locale: const Locale('ru'),
      ),
    );
    await tester.pumpAndSettle();
    await _shoot(
      tester,
      find.byType(RepaintBoundary).first,
      '07_reader_russian',
    );
    _ignoreAudioPluginNoise(tester);
  });

  testWidgets('settings carries the disclaimer', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      // In the app this screen is a tab inside the shell's Scaffold; on its
      // own its InkWells have no Material ancestor.
      _app(
        const Scaffold(
          backgroundColor: Color(0xFF15161C),
          body: SafeArea(child: SettingsScreen()),
        ),
        theme: await flatTheme(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -4000));
    await tester.pumpAndSettle();
    await _shoot(
      tester,
      find.byType(RepaintBoundary).first,
      '08_settings_disclaimer',
    );
  });

  testWidgets('tasbih back button', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      _app(const TasbihScreen(), theme: await flatTheme()),
    );
    await tester.pumpAndSettle();
    await _shoot(tester, find.byType(RepaintBoundary).first, '09_tasbih');
  });

  /// Loads the manifest and expands a pack for real, off the fake clock, so a
  /// screen that reads it finds it there.
  Future<HadithLibraryController> readyLibrary(
    WidgetTester tester,
    String slug,
  ) async {
    final library = HadithLibraryController();
    await tester.runAsync(() async {
      await library.load();
      await library.ensureUnpacked(
        library.books.firstWhere((b) => b.slug == slug),
      );
    });
    return library;
  }

  testWidgets('duas read clean, no separator line', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({});
    final library = await readyLibrary(tester, DuasScreen.slug);
    await tester.pumpWidget(
      _app(
        ChangeNotifierProvider<HadithLibraryController>.value(
          value: library,
          child: const DuasScreen(),
        ),
        theme: await flatTheme(),
      ),
    );
    await settleReal(tester);
    await _shoot(
      tester,
      find.byType(RepaintBoundary).first,
      '10_duas_occasions',
    );

    await tester.tap(find.textContaining('new garment').first);
    await settleReal(tester);
    await _shoot(tester, find.byType(RepaintBoundary).first, '11_duas_detail');
  });

  testWidgets('hadith: chapter opens as one continuous read', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({});
    final library = await readyLibrary(tester, 'abu-dawud');
    await tester.pumpWidget(
      _app(
        ChangeNotifierProvider<HadithLibraryController>.value(
          value: library,
          child: HadithBookScreen(
            book: library.books.firstWhere((b) => b.slug == 'abu-dawud'),
          ),
        ),
        theme: await flatTheme(),
      ),
    );
    await settleReal(tester, rounds: 25);
    await _shoot(tester, find.byType(RepaintBoundary).first, '12_hadith_book');

    // The chevron opens the bab index in place -- the tap that used to do
    // nothing but collapse the card.
    await tester.tap(find.byIcon(Icons.expand_more).first);
    await settleReal(tester);
    await _shoot(tester, find.byType(RepaintBoundary).first, '13_hadith_babs');

    // Tapping the row itself is shot separately: replacing the tree here would
    // dispose the book screen, and sqflite hands both stores the same handle,
    // so its close would shut the database under the next screen.
  });

  testWidgets('hadith: a whole kitab in one scroll', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({});
    await readyLibrary(tester, 'abu-dawud');

    final store = HadithStore();
    late final List<HadithChapter> chapters;
    await tester.runAsync(() async {
      await store.open('abu-dawud');
      chapters = await store.chapters();
    });
    // Chapter 2, "Prayer (Kitab Al-Salat)" -- the one in the bug report.
    await tester.pumpWidget(
      _app(
        HadithChapterScreen(store: store, chapter: chapters[1]),
        theme: await flatTheme(),
      ),
    );
    await settleReal(tester, rounds: 20);
    await _shoot(
      tester,
      find.byType(RepaintBoundary).first,
      '14_hadith_continuous',
    );

    await tester.tap(find.byType(FloatingActionButton).first);
    await settleReal(tester);
    await _shoot(
      tester,
      find.byType(RepaintBoundary).first,
      '15_hadith_chapter_index',
    );
    await store.close();
  });
}
