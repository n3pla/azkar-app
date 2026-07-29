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
}
