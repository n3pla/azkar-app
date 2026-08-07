import 'dart:io';

import 'package:azkar_app/controllers/hadith_library_controller.dart';
import 'package:azkar_app/controllers/theme_controller.dart';
import 'package:azkar_app/l10n/gen/app_localizations.dart';
import 'package:azkar_app/screens/hadith_books_screen.dart';
import 'package:azkar_app/theme/badr.dart';
import 'package:azkar_app/theme/sky_theme.dart';
import 'package:azkar_app/widgets/live_sky_background.dart';
import 'package:azkar_app/widgets/qibla_dial.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Renders the screens this pass reworked, so they can be looked at rather
/// than reasoned about. `flutter test --update-goldens` rewrites the images;
/// a plain run then fails if any of them drifts.
Future<void> _loadFont(String family, String path) async {
  final bytes = File(path).readAsBytesSync();
  await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer))))
      .load();
}

Widget _app(Widget child, {ThemeController? theme}) => MultiProvider(
  providers: [
    ChangeNotifierProvider<ThemeController>.value(
      value: theme ?? ThemeController(),
    ),
    ChangeNotifierProvider(create: (_) => HadithLibraryController()..load()),
  ],
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    // Inter is the app's UI face; without naming it here the golden renders
    // every Latin glyph as a fallback box.
    theme: ThemeData.dark().copyWith(
      textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Inter'),
    ),
    home: child,
  ),
);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFont('Inter', 'assets/fonts/Inter-Regular.ttf');
    await _loadFont('Noto Naskh Arabic', 'assets/fonts/NotoNaskhArabic-Regular.ttf');
    await _loadFont('DM Mono', 'assets/fonts/DMMono-Regular.ttf');
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('hadith library grid', (tester) async {
    phone(tester);
    // Pinned to a flat background: with the live sky behind it this golden
    // changes with the wall clock and fails every run but one.
    final theme = ThemeController();
    await theme.setBackground(AppBackground.midnight);
    await tester.pumpWidget(_app(const HadithBooksScreen(), theme: theme));
    // The manifest load is a rootBundle read; let it land.
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(HadithBooksScreen),
      matchesGoldenFile('goldens/screen_hadith_grid.png'),
    );
  });

  for (final state in [
    (name: 'far', delta: 63.0, aligned: false),
    (name: 'aligned', delta: 1.5, aligned: true),
  ]) {
    testWidgets('qibla dial ${state.name}', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        _app(
          Scaffold(
            backgroundColor: const Color(0xFF0A0D16),
            body: Padding(
              padding: const EdgeInsets.all(18),
              child: QiblaDial(
                heading: 168,
                delta: state.delta,
                aligned: state.aligned,
                accent: const Color(0xFF7FB2D9),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await expectLater(
        find.byType(QiblaDial),
        matchesGoldenFile('goldens/screen_qibla_${state.name}.png'),
      );
    });
  }

  for (final background in [
    AppBackground.midnight,
    AppBackground.rose,
    AppBackground.blush,
    AppBackground.olive,
  ]) {
    testWidgets('background ${background.name}', (tester) async {
      phone(tester);
      final theme = ThemeController();
      await theme.setBackground(background);
      await tester.pumpWidget(
        _app(
          Scaffold(
            backgroundColor: Colors.transparent,
            // The glass card is the point: a background is only good if
            // translucent black over it still reads. Judge them together.
            body: Stack(
              fit: StackFit.expand,
              children: [
                const LiveSkyBackground(),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: BadrGlass(
                      padding: const EdgeInsets.all(18),
                      accent: background.accent,
                      active: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            background.name.toUpperCase(),
                            style: Badr.eyebrow(
                              size: 11,
                              tracking: 0.16,
                            ).copyWith(color: background.accent),
                          ),
                          const SizedBox(height: 10),
                          Text('Asr 17:37', style: Badr.label(size: 16)),
                          const SizedBox(height: 6),
                          Text(
                            'Secondary line over glass',
                            style: Badr.sub(size: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          theme: theme,
        ),
      );
      await tester.pump();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/screen_bg_${background.name}.png'),
      );
    });
  }
}
