import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azkar_app/controllers/theme_controller.dart';
import 'package:azkar_app/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults to no explicit skin selected', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = ThemeController();
    await controller.load();

    expect(controller.selectedSkin, isNull);
  });

  test('selectSkin persists and round-trips through a fresh instance', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = ThemeController();
    await controller.load();

    await controller.selectSkin(AppSkin.rose, origin: const Offset(10, 20));
    expect(controller.selectedSkin, AppSkin.rose);
    expect(controller.lastChangeOrigin, const Offset(10, 20));

    final reloaded = ThemeController();
    await reloaded.load();
    expect(reloaded.selectedSkin, AppSkin.rose);
  });

  test('ignores a stale pre-skin-system prefs value under the old key', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'dark'});
    final controller = ThemeController();
    await controller.load();

    expect(controller.selectedSkin, isNull);
  });
}
