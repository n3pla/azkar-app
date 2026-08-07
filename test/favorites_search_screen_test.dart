import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azkar_app/controllers/favorites_controller.dart';
import 'package:azkar_app/controllers/theme_controller.dart';
import 'package:azkar_app/data/azkar_repository.dart';
import 'package:azkar_app/l10n/gen/app_localizations.dart';
import 'package:azkar_app/screens/favorites_screen.dart';
import 'package:azkar_app/screens/search_screen.dart';
import 'package:azkar_app/services/audio_service.dart';

// Kept in a separate file from widget_test.dart: mixing these with the
// AzkarApp-level tests in the same file/isolate caused `runAsync` calls here
// to hang indefinitely, apparently from leftover state (e.g. the
// PrayerTimesCard's Timer.periodic) bleeding across tests in the same
// isolate. Splitting gives each file its own isolate.
//
// Pumped standalone rather than via the full AzkarApp, which creates its own
// AzkarRepository inside a widget's initState -- a Future started there runs
// in testWidgets' fake-async zone and can never resolve, no matter how it's
// later awaited. Pre-loading the repository and favorites controller via
// `runAsync` *before* pumpWidget, then handing those already-resolved
// instances in directly, sidesteps that entirely.
Future<void> _pumpScreen(
  WidgetTester tester,
  Widget screen, {
  Set<String> favoriteIds = const {},
}) async {
  SharedPreferences.setMockInitialValues({
    'favorite_dhikr_ids': favoriteIds.toList(),
  });

  final repository = AzkarRepository();
  final favoritesController = FavoritesController();
  // Not calling .load() here: it starts a real Timer.periodic, which is
  // exactly the kind of cross-test leak this file's isolate split (see the
  // comment above) exists to avoid. The default (unloaded) controller state
  // is all DhikrTile needs for its sky-accent lookup.
  final themeController = ThemeController();
  await tester.runAsync(() async {
    await repository.loadCategories();
    await favoritesController.load();
  });

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AzkarRepository>.value(value: repository),
        ChangeNotifierProvider<FavoritesController>.value(
          value: favoritesController,
        ),
        ChangeNotifierProvider<ThemeController>.value(value: themeController),
        ChangeNotifierProvider(create: (_) => AudioService()),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: screen),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('FavoritesScreen shows a previously favorited dhikr', (
    WidgetTester tester,
  ) async {
    // "adhkar_1" is a real id from assets/azkar/morning.json.
    await _pumpScreen(
      tester,
      const FavoritesScreen(),
      favoriteIds: {'adhkar_1'},
    );

    // "adhkar_1" isn't globally unique -- it appears in both morning.json and
    // evening.json -- so this may match more than one tile; what matters
    // here is that at least one favorited item rendered, not the exact count.
    expect(find.byIcon(Icons.favorite), findsWidgets);
    expect(
      find.text(
        'No favorites yet. Tap the heart icon on any dhikr to add it here.',
      ),
      findsNothing,
    );
  });

  testWidgets('FavoritesScreen shows the empty state with no favorites', (
    WidgetTester tester,
  ) async {
    await _pumpScreen(tester, const FavoritesScreen());

    expect(find.byIcon(Icons.favorite), findsNothing);
    expect(
      find.text(
        'No favorites yet. Tap the heart icon on any dhikr to add it here.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('SearchScreen finds a known dhikr and can favorite it', (
    WidgetTester tester,
  ) async {
    await _pumpScreen(tester, const SearchScreen());

    await tester.enterText(find.byType(TextField), 'Allah');
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byIcon(Icons.favorite_border), findsWidgets);
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pump();

    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });
}
