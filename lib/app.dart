import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'controllers/favorites_controller.dart';
import 'controllers/locale_controller.dart';
import 'controllers/prayer_settings_controller.dart';
import 'controllers/streak_controller.dart';
import 'controllers/telegram_controller.dart';
import 'controllers/theme_controller.dart';
import 'data/azkar_repository.dart';
import 'l10n/gen/app_localizations.dart';
import 'screens/greeting_screen.dart';
import 'services/audio_service.dart';
import 'theme/app_theme.dart';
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
        ChangeNotifierProvider(create: (_) => PrayerSettingsController()..load()),
        ChangeNotifierProvider(create: (_) => StreakController()..load()),
        ChangeNotifierProvider(create: (_) => AudioService()),
        ChangeNotifierProvider(create: (_) => TelegramController()..init()),
        Provider(create: (_) => AzkarRepository()),
      ],
      child: Consumer2<ThemeController, LocaleController>(
        builder: (context, themeController, localeController, _) {
          // Telegram Mini-App theming no longer drives app colors -- the
          // accent-derived engine is the only theme source now, always
          // starting dark with the Ice accent until the user changes it.
          final fontFamily = localeController.locale.languageCode == 'ar'
              ? 'Amiri'
              : 'Manrope';
          final effectiveTheme = AppTheme.build(
            themeController.tokens,
            fontFamily: fontFamily,
          );

          return MaterialApp(
            title: 'Azkar & Dhikr',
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
            navigatorObservers: [
              context.read<TelegramController>().navigatorObserver,
            ],
            builder: (context, child) =>
                SkinTransitionOverlay(child: child!),
            home: const GreetingScreen(),
          );
        },
      ),
    );
  }
}
