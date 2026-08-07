import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azkar_app/controllers/theme_controller.dart';
import 'package:azkar_app/theme/accent_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults to dark mode with the Ice accent', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = ThemeController();
    await controller.load();

    expect(controller.dark, isTrue);
    expect(controller.accent, defaultAccent);
  });

  test('setAccent persists and round-trips through a fresh instance', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = ThemeController();
    await controller.load();

    const jade = Color(0xFF4fd1a5);
    await controller.setAccent(jade, origin: const Offset(10, 20));
    expect(controller.accent, jade);
    expect(controller.lastChangeOrigin, const Offset(10, 20));

    final reloaded = ThemeController();
    await reloaded.load();
    expect(reloaded.accent, jade);
  });

  test('setDark persists and round-trips through a fresh instance', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = ThemeController();
    await controller.load();

    await controller.setDark(false);
    expect(controller.dark, isFalse);

    final reloaded = ThemeController();
    await reloaded.load();
    expect(reloaded.dark, isFalse);
  });

  // The home screen has no clock of its own: the arc's sun marker, the "until
  // X" countdown and the NOW row all advance because this controller ticks and
  // notifies. If the tick stops firing or stops publishing a fresh `now`, the
  // home screen silently freezes at whatever time it was opened.
  testWidgets('the minute clock advances now and notifies', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = ThemeController();
    await controller.load();

    var notifications = 0;
    controller.addListener(() => notifications++);
    final before = controller.now;

    await tester.pump(const Duration(minutes: 3));

    // Once per minute, each one republishing the wall clock. `pump` advances
    // fake time only, so `DateTime.now()` barely moves -- this pins the
    // cadence and that `now` is re-read, not that it jumped three minutes.
    expect(notifications, 3);
    expect(controller.now.isBefore(before), isFalse);
    expect(
      controller.minutesOfDay,
      controller.now.hour * 60 + controller.now.minute,
    );

    // Not addTearDown: the binding checks for pending timers before tear-downs
    // run, and the clock is periodic.
    controller.dispose();
  });
}
