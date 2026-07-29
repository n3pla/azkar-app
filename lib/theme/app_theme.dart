import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/glow_card.dart';
import 'accent_theme.dart';

/// Builds the app's [ThemeData] from the accent-derived [AppTokens].
///
/// Replaces the old fixed Stone/Rose/Dark skin system: there is now exactly
/// one theme shape, parameterised by the 10 computed tokens. Border radius
/// is 0 everywhere by default -- the design's only rounded elements (the nav
/// pill, circular buttons/dots/toggles) opt in to rounding explicitly at the
/// widget level rather than through the theme.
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
      fontFamily: fontFamily == 'Manrope' ? null : fontFamily,
      scaffoldBackgroundColor: t.bg,
      splashFactory: NoSplash.splashFactory,
      dividerColor: t.div,
      dividerTheme: DividerThemeData(color: t.div, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: t.tile,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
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
      textTheme:
          (fontFamily == 'Manrope'
                  ? GoogleFonts.manropeTextTheme(
                      ThemeData(brightness: colorScheme.brightness).textTheme,
                    )
                  : ThemeData(
                      brightness: colorScheme.brightness,
                    ).textTheme.apply(fontFamily: fontFamily))
              .apply(bodyColor: t.text, displayColor: t.text),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.tile,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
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
