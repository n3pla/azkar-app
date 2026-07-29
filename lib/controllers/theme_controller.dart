import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class ThemeController extends ChangeNotifier {
  // Different key than the old plain-ThemeMode version so a stale stored
  // value from before the skin system existed is never misread.
  static const _prefsKey = 'app_skin';

  // Null means "no explicit choice yet" -- the app follows Telegram's theme
  // (see AppTheme.fromTelegram) until the user picks one of the three skins.
  AppSkin? _selectedSkin;
  AppSkin? get selectedSkin => _selectedSkin;

  // Where the skin-picker tap landed, in global coordinates -- used as the
  // origin point for the circular-reveal transition.
  Offset? _lastChangeOrigin;
  Offset? get lastChangeOrigin => _lastChangeOrigin;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_prefsKey);
    _selectedSkin = stored == null
        ? null
        : AppSkin.values.firstWhere(
            (skin) => skin.name == stored,
            orElse: () => AppSkin.stone,
          );
    notifyListeners();
  }

  Future<void> selectSkin(AppSkin skin, {Offset? origin}) async {
    _selectedSkin = skin;
    _lastChangeOrigin = origin;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, skin.name);
  }
}
