import 'package:azkar_app/controllers/favorites_controller.dart';
import 'package:azkar_app/controllers/streak_controller.dart';
import 'package:azkar_app/controllers/theme_controller.dart';
import 'package:azkar_app/l10n/gen/app_localizations.dart';
import 'package:azkar_app/models/azkar.dart';
import 'package:azkar_app/screens/azkar_list_screen.dart';
import 'package:azkar_app/services/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Dhikr _dhikr(String id, int reps) => Dhikr(
  id: id,
  arabic: 'ذكر $id',
  transliteration: 'dhikr $id',
  translation: const {'en': 'remembrance'},
  repeatCount: reps,
);

final _category = AzkarCategory(
  id: 'morning',
  title: 'Morning',
  items: [_dhikr('a', 3), _dhikr('b', 1), _dhikr('c', 2)],
);

Widget _app() => MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => FavoritesController()),
    ChangeNotifierProvider(create: (_) => StreakController()),
    ChangeNotifierProvider(create: (_) => ThemeController()),
    // The reader plays the dhikr's recitation and stops it when you page away.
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
    home: AzkarListScreen(category: _category),
  ),
);

void main() {
  testWidgets('tapping anywhere counts reps and caps at the target', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.text('× 3'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    await tester.tapAt(const Offset(200, 300));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    // Two more taps finish this dhikr; further taps must not overshoot.
    for (var i = 0; i < 4; i++) {
      await tester.tapAt(const Offset(200, 300));
      await tester.pump();
    }
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Done'), findsWidgets);
  });

  testWidgets('Next advances to the following dhikr', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();

    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.text('× 1'), findsOneWidget);
  });

  testWidgets('the browse sheet jumps straight to the chosen dhikr', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.format_list_bulleted));
    await tester.pumpAndSettle();
    expect(find.text('3 azkar'), findsOneWidget);

    // The third dhikr appears twice once the browser is open (reader beneath +
    // list), so pick the card in the list.
    await tester.tap(find.text('ذكر c').last);
    await tester.pumpAndSettle();

    expect(find.text('3 / 3'), findsOneWidget);
    // Its counter is seeded fresh, not carried over from the first dhikr.
    expect(find.text('× 2'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });
}
