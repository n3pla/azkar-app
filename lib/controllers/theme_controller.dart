import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/accent_theme.dart';
import '../theme/sky_theme.dart';

/// Drives the theme engine: the Badr Lite design's accent is entirely
/// time-of-day-derived (a live sky, one of three palettes), rather than a
/// manually-picked color. [accent]/[dark]/[tokens] are kept around only for
/// screens that haven't been restyled onto the sky system yet.
class ThemeController extends ChangeNotifier {
  static const _accentKey = 'accent_color';
  static const _darkKey = 'is_dark';
  static const _skyPaletteKey = 'sky_palette';
  static const _backgroundKey = 'app_background';

  Color _accent = defaultAccent;
  Color get accent => _accent;

  bool _dark = true;
  bool get dark => _dark;

  AppTokens get tokens => buildTheme(_accent, _dark);

  SkyPalette _skyPalette = SkyPalette.full;
  SkyPalette get skyPalette => _skyPalette;

  AppBackground _background = AppBackground.sky;
  AppBackground get background => _background;

  /// Whether the background is the live time-of-day sky rather than one of the
  /// flat schemes -- the sun, the stars and the horizon haze only exist there.
  bool get isLiveSky => _background == AppBackground.sky;

  DateTime _now = DateTime.now();
  Timer? _clock;

  /// Wall clock as of the last tick. The single minute-cadence clock in the
  /// app -- screens that need to advance with time watch this rather than
  /// running timers of their own.
  DateTime get now => _now;

  /// Minutes since midnight, ticking once a minute.
  int get minutesOfDay => _now.hour * 60 + _now.minute;

  /// The colours everything else reads: the live sky for the current time of
  /// day, or the chosen flat scheme. Screens ask for `sky.accent` all over the
  /// app, so substituting here is what makes a flat background retint the
  /// whole UI instead of only the backdrop.
  SkyColors get sky =>
      isLiveSky ? computeSky(minutesOfDay, _skyPalette) : _background.colors;

  // Where the appearance/accent tap landed, in global coordinates -- used as
  // the origin point for the circular-reveal transition.
  Offset? _lastChangeOrigin;
  Offset? get lastChangeOrigin => _lastChangeOrigin;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final storedAccent = prefs.getInt(_accentKey);
    if (storedAccent != null) _accent = Color(storedAccent);
    _dark = prefs.getBool(_darkKey) ?? true;
    final storedPalette = prefs.getString(_skyPaletteKey);
    if (storedPalette != null) {
      _skyPalette = SkyPalette.values.firstWhere(
        (p) => p.name == storedPalette,
        orElse: () => SkyPalette.full,
      );
    }
    final storedBackground = prefs.getString(_backgroundKey);
    if (storedBackground != null) {
      _background = AppBackground.values.firstWhere(
        (b) => b.name == storedBackground,
        orElse: () => AppBackground.sky,
      );
    }
    _startClock();
    notifyListeners();
  }

  void _startClock() {
    _clock?.cancel();
    // Advances the live sky/accent once a minute, same cadence as the
    // prototype's componentDidMount clock.
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      _now = DateTime.now();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  Future<void> setDark(bool dark, {Offset? origin}) async {
    _dark = dark;
    _lastChangeOrigin = origin;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkKey, dark);
  }

  Future<void> setBackground(AppBackground background, {Offset? origin}) async {
    _background = background;
    _lastChangeOrigin = origin;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_backgroundKey, background.name);
  }

  Future<void> setAccent(Color accent, {Offset? origin}) async {
    _accent = accent;
    _lastChangeOrigin = origin;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_accentKey, accent.toARGB32());
  }

  Future<void> setSkyPalette(SkyPalette palette, {Offset? origin}) async {
    _skyPalette = palette;
    _lastChangeOrigin = origin;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_skyPaletteKey, palette.name);
  }
}
