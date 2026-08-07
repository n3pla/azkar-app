import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azkar_app/app.dart';

void main() {
  testWidgets('App opens straight on the home shell, no greeting', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const AzkarApp());
    await tester.pump();

    // No launch interstitial: the first frame is already the home shell.
    expect(find.text('Peace be upon you'), findsNothing);
    expect(find.text('السلام عليكم'), findsNothing);

    // No app bar in this design -- the nav is a cluster of icon buttons
    // where only the active tab shows its (uppercase) label.
    expect(find.text('HOME'), findsOneWidget);
    expect(find.text('QURAN'), findsNothing);
    expect(find.byType(AppBar), findsNothing);

    // Tear the tree down inside the test: ThemeController runs a one-minute
    // clock to advance the live sky, and only its dispose cancels it. Leaving
    // the app mounted past the end of the test trips the binding's "a Timer is
    // still pending" check.
    await tester.pumpWidget(const SizedBox.shrink());
    // ...and let LocationService's 15s position timeout expire. Under
    // fake_async it never fires on its own, so it would count as pending too.
    await tester.pump(const Duration(seconds: 20));
  });
}
