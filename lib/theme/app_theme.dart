import 'package:flutter/material.dart';

import '../services/telegram/telegram_models.dart';

class AppTheme {
  AppTheme._();

  static const Color _darkBackground = Color(0xFF121417);
  static const Color _darkSurface = Color(0xFF1B1E22);
  static const Color _gold = Color(0xFFC9A227);
  static const Color _offWhite = Color(0xFFF5F3EE);

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _gold,
      brightness: Brightness.dark,
    ).copyWith(
      surface: _darkBackground,
      primary: _gold,
      onSurface: _offWhite,
    );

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

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _gold,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      appBarTheme: const AppBarTheme(elevation: 0),
    );
  }

  /// Builds a theme from Telegram's `themeParams` — a flat set of ~7 colors,
  /// not a full Material 3 tonal palette, so exact pixel parity with
  /// Telegram's own chrome isn't the goal; this gets visually "close enough"
  /// by seeding a ColorScheme off the button color and overriding the
  /// surface/text slots directly where Telegram gives us real values.
  static ThemeData fromTelegram(
    TelegramThemeParams? params,
    Brightness brightness,
  ) {
    if (params == null) {
      return brightness == Brightness.dark ? dark : light;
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
