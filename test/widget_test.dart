import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azkar_app/app.dart';

void main() {
  testWidgets('Greeting screen shows the three-language peace greeting', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const AzkarApp());
    await tester.pump();

    expect(find.text('Peace be upon you'), findsOneWidget);
    expect(find.text('Мир вам'), findsOneWidget);
  });

  testWidgets('App navigates from greeting to the home shell with nav tabs', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const AzkarApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Azkar & Dhikr'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
