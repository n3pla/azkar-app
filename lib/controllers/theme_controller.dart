import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/accent_theme.dart';

/// Drives the accent-derived theme engine: one accent color + a dark/light
/// flag, from which [AppTokens] computes the whole palette.
///
/// Replaces the old three-skin (Stone/Rose/Dark) system. The app starts in
/// dark mode with the default Ice accent until the user changes either in
/// Settings; Telegram Mini-App theming no longer feeds into app colors.
class ThemeController extends ChangeNotifier {
  static const _accentKey = 'accent_color';
  static const _darkKey = 'is_dark';

  Color _accent = defaultAccent;
  Color get accent => _accent;

  bool _dark = true;
  bool get dark => _dark;

  AppTokens get tokens => buildTheme(_accent, _dark);

  // Where the appearance/accent tap landed, in global coordinates -- used as
  // the origin point for the circular-reveal transition.
  Offset? _lastChangeOrigin;
  Offset? get lastChangeOrigin => _lastChangeOrigin;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final storedAccent = prefs.getInt(_accentKey);
    if (storedAccent != null) _accent = Color(storedAccent);
    _dark = prefs.getBool(_darkKey) ?? true;
    notifyListeners();
  }

  Future<void> setDark(bool dark, {Offset? origin}) async {
    _dark = dark;
    _lastChangeOrigin = origin;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkKey, dark);
  }

  Future<void> setAccent(Color accent, {Offset? origin}) async {
    _accent = accent;
    _lastChangeOrigin = origin;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_accentKey, accent.toARGB32());
  }
}
