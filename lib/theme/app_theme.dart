import 'package:flutter/material.dart';

import '../services/telegram/telegram_models.dart';

/// The three selectable visual skins, replacing a plain light/dark toggle.
/// Each has its own art set under `assets/skins/<assetFolder>/` and
/// `assets/categories/<assetFolder>/`.
enum AppSkin { stone, rose, dark }

extension AppSkinX on AppSkin {
  Brightness get brightness =>
      this == AppSkin.dark ? Brightness.dark : Brightness.light;

  String get assetFolder => switch (this) {
    AppSkin.stone => 'stone',
    AppSkin.rose => 'rose',
    AppSkin.dark => 'dark',
  };
}

class AppTheme {
  AppTheme._();

  static const Color _darkBackground = Color(0xFF121417);
  static const Color _darkSurface = Color(0xFF1B1E22);
  static const Color _gold = Color(0xFFC9A227);
  static const Color _offWhite = Color(0xFFF5F3EE);

  static const Color _stoneBackground = Color(0xFFF5F2EA);
  static const Color _stoneSurface = Color(0xFFFFFFFF);
  static const Color _stoneAccent = Color(0xFFB08D57);
  static const Color _stoneText = Color(0xFF3A342C);

  static const Color _roseBackground = Color(0xFFFCECEF);
  static const Color _roseSurface = Color(0xFFFFF6F8);
  static const Color _roseAccent = Color(0xFFC97B92);
  static const Color _roseText = Color(0xFF6B3A46);

  static ThemeData forSkin(AppSkin skin) => switch (skin) {
    AppSkin.stone => stone,
    AppSkin.rose => rose,
    AppSkin.dark => dark,
  };

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _gold,
      brightness: Brightness.dark,
    ).copyWith(surface: _darkBackground, primary: _gold, onSurface: _offWhite);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _darkBackground,
      cardTheme: CardThemeData(
        color: _darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _darkBackground,
        foregroundColor: _offWhite,
        elevation: 0,
      ),
      textTheme: ThemeData.dark().textTheme.apply(
        bodyColor: _offWhite,
        displayColor: _offWhite,
      ),
    );
  }

  static ThemeData get stone {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _stoneAccent,
      brightness: Brightness.light,
    ).copyWith(surface: _stoneSurface, primary: _stoneAccent);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _stoneBackground,
      cardTheme: CardThemeData(
        color: _stoneSurface,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _stoneBackground,
        foregroundColor: _stoneText,
        elevation: 0,
      ),
    );
  }

  static ThemeData get rose {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _roseAccent,
      brightness: Brightness.light,
    ).copyWith(surface: _roseSurface, primary: _roseAccent);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _roseBackground,
      cardTheme: CardThemeData(
        color: _roseSurface,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _roseBackground,
        foregroundColor: _roseText,
        elevation: 0,
      ),
    );
  }

  /// Builds a theme from Telegram's `themeParams` — a flat set of ~7 colors,
  /// not a full Material 3 tonal palette, so exact pixel parity with
  /// Telegram's own chrome isn't the goal; this gets visually "close enough"
  /// by seeding a ColorScheme off the button color and overriding the
  /// surface/text slots directly where Telegram gives us real values. Used
  /// only until the user explicitly picks one of the three skins above.
  static ThemeData fromTelegram(
    TelegramThemeParams? params,
    Brightness brightness,
  ) {
    if (params == null) {
      return brightness == Brightness.dark ? dark : stone;
    }

    var colorScheme = ColorScheme.fromSeed(
      seedColor: params.buttonColor ?? _gold,
      brightness: brightness,
    );
    if (params.backgroundColor != null) {
      colorScheme = colorScheme.copyWith(surface: params.backgroundColor);
    }
    if (params.textColor != null) {
      colorScheme = colorScheme.copyWith(onSurface: params.textColor);
    }

    final backgroundColor =
        params.backgroundColor ??
        (brightness == Brightness.dark ? _darkBackground : null);
    final baseTextTheme = (brightness == Brightness.dark
        ? ThemeData.dark()
        : ThemeData.light()).textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: backgroundColor,
      cardTheme: CardThemeData(
        color: params.secondaryBackgroundColor,
        elevation: brightness == Brightness.dark ? 0 : 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundColor,
        foregroundColor: params.textColor,
        elevation: 0,
      ),
      textTheme: baseTextTheme.apply(
        bodyColor: params.textColor,
        displayColor: params.textColor,
      ),
    );
  }
}
