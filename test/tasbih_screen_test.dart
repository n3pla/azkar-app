import 'package:azkar_app/l10n/gen/app_localizations.dart';
import 'package:azkar_app/screens/tasbih_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app() => const MaterialApp(
  localizationsDelegates: [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: TasbihScreen(),
);

void main() {
  testWidgets('the back arrow pops instead of cycling the dhikr', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    // Pushed the way the app pushes it, so maybePop has something to pop.
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const TasbihScreen()),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(TasbihScreen), findsOneWidget);

    // The dhikr block used to be painted over this button and swallow the tap,
    // cycling the dhikr instead of going back.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.byType(TasbihScreen), findsNothing);
  });

  testWidgets('tapping anywhere counts, and completing a round resets it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('0'), findsOneWidget);
    expect(find.text('Round 1 of 3'), findsOneWidget);

    // A tap anywhere on the screen counts -- not just on a button.
    await tester.tapAt(const Offset(200, 400));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    // Subhanallah's target is 33: the 33rd tap closes the round, resetting
    // the count and advancing the round counter.
    for (var i = 0; i < 32; i++) {
      await tester.tapAt(const Offset(200, 400));
    }
    await tester.pump();

    expect(find.text('0'), findsOneWidget);
    expect(find.text('Round 2 of 3'), findsOneWidget);
  });

  testWidgets('the bead design button cycles without counting', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('DOTS'), findsOneWidget);

    await tester.tap(find.text('DOTS'));
    await tester.pump();

    expect(find.text('RINGS'), findsOneWidget);
    expect(find.text('0'), findsOneWidget); // the tap did not increment
  });
}
