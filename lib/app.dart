import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'controllers/favorites_controller.dart';
import 'controllers/locale_controller.dart';
import 'controllers/prayer_settings_controller.dart';
import 'controllers/hadith_library_controller.dart';
import 'controllers/quran_bookmarks_controller.dart';
import 'controllers/quran_settings_controller.dart';
import 'controllers/streak_controller.dart';
import 'controllers/theme_controller.dart';
import 'data/azkar_repository.dart';
import 'l10n/gen/app_localizations.dart';
import 'screens/home_shell.dart';
import 'services/audio_service.dart';
import 'services/quran_audio_service.dart';
import 'theme/accent_theme.dart';
import 'theme/app_theme.dart';
import 'theme/fonts.dart';
import 'widgets/skin_transition.dart';

class AzkarApp extends StatelessWidget {
  const AzkarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()..load()),
        ChangeNotifierProvider(create: (_) => LocaleController()..load()),
        ChangeNotifierProvider(create: (_) => FavoritesController()..load()),
        ChangeNotifierProvider(
          create: (_) => PrayerSettingsController()..load(),
        ),
        ChangeNotifierProvider(create: (_) => StreakController()..load()),
        ChangeNotifierProvider(create: (_) => AudioService()),
        ChangeNotifierProvider(create: (_) => QuranAudioService()),
        ChangeNotifierProvider(
          create: (_) => QuranBookmarksController()..load(),
        ),
        ChangeNotifierProvider(create: (_) => QuranSettingsController()..load()),
        ChangeNotifierProvider(create: (_) => HadithLibraryController()..load()),
        Provider(create: (_) => AzkarRepository()),
      ],
      child: Consumer2<ThemeController, LocaleController>(
        builder: (context, themeController, localeController, _) {
          // The Badr Lite design's accent is the live time-of-day sky color,
          // not a manually-picked one -- feed it into the *global* ColorScheme so
          // every default-themed widget (not just screens that explicitly
          // read ThemeController.sky) tracks it automatically.
          final fontFamily = localeController.locale.languageCode == 'ar'
              ? kArabicFontFamily
              : kUiFontFamily;
          final effectiveTheme = AppTheme.build(
            withAccent(themeController.tokens, themeController.sky.accent),
            fontFamily: fontFamily,
          );

          return MaterialApp(
            title: 'Muawiyah',
            theme: effectiveTheme,
            darkTheme: effectiveTheme,
            themeMode: ThemeMode.dark,
            locale: localeController.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => SkinTransitionOverlay(child: child!),
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
