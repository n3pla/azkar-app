import 'package:flutter/material.dart';

import '../widgets/glow_card.dart';
import 'accent_theme.dart';

/// Shared corner radii for the Badr Lite design -- glass cards/sheets are
/// rounded throughout, unlike the old radius-0 wireframe look.
class AppRadius {
  AppRadius._();
  static const double card = 18;
  static const double sheet = 26;
  static const double pill = 999;
}

/// Builds the app's [ThemeData] from the accent-derived [AppTokens].
///
/// Card/input default radius is [AppRadius.card] -- the Badr Lite design
/// rounds every glass card, unlike the old radius-0 wireframe look.
class AppTheme {
  AppTheme._();

  static ThemeData build(AppTokens t, {required String fontFamily}) {
    final colorScheme = ColorScheme(
      brightness: relLum(t.bg) < 0.5 ? Brightness.dark : Brightness.light,
      primary: t.acc,
      onPrimary: t.onAcc,
      secondary: t.acc2,
      onSecondary: t.onAcc,
      error: const Color(0xFFE5484D),
      onError: Colors.white,
      surface: t.surface,
      onSurface: t.text,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      // Every family is bundled now, so this is a plain family name -- no
      // font package indirection, and no weights missing from the registry.
      fontFamily: fontFamily,
      scaffoldBackgroundColor: t.bg,
      splashFactory: NoSplash.splashFactory,
      dividerColor: t.div,
      dividerTheme: DividerThemeData(color: t.div, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: t.tile,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: t.div),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: t.bg,
        foregroundColor: t.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: t.surface.withValues(alpha: 0.78),
        indicatorColor: t.acc.withValues(alpha: 0.2),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      // `fontFamily` above already applies the family to every text style, so
      // this only needs to carry the colors.
      textTheme: ThemeData(brightness: colorScheme.brightness).textTheme.apply(
        bodyColor: t.text,
        displayColor: t.text,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.tile,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          borderSide: BorderSide(color: t.div),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(cursorColor: t.acc),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: t.acc),
      iconTheme: IconThemeData(color: t.acc),
      extensions: [AppTokensExtension(t)],
    );
  }
}
