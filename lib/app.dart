import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'controllers/favorites_controller.dart';
import 'controllers/locale_controller.dart';
import 'controllers/prayer_settings_controller.dart';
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
        ChangeNotifierProvider(create: (_) => AudioService()),
        ChangeNotifierProvider(create: (_) => TelegramController()..init()),
        Provider(create: (_) => AzkarRepository()),
      ],
      child: Consumer3<ThemeController, LocaleController, TelegramController>(
        builder: (context, themeController, localeController, telegramController, _) {
          final selectedSkin = themeController.selectedSkin;
          final inTelegram = telegramController.isInTelegram;

          final ThemeData effectiveTheme;
          final Brightness effectiveBrightness;
          if (selectedSkin != null) {
            // The user has explicitly picked a skin -- that wins over
            // Telegram's own theme from here on, for this session and future
            // ones, until they pick a different skin.
            effectiveTheme = AppTheme.forSkin(selectedSkin);
            effectiveBrightness = selectedSkin.brightness;
          } else if (inTelegram) {
            effectiveTheme = AppTheme.fromTelegram(
              telegramController.themeParams,
              telegramController.brightness,
            );
            effectiveBrightness = telegramController.brightness;
          } else {
            effectiveTheme = AppTheme.stone;
            effectiveBrightness = Brightness.light;
          }

          return MaterialApp(
            title: 'Azkar & Dhikr',
            theme: effectiveTheme,
            darkTheme: effectiveTheme,
            themeMode: effectiveBrightness == Brightness.dark
                ? ThemeMode.dark
                : ThemeMode.light,
            locale: localeController.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            navigatorObservers: [telegramController.navigatorObserver],
            builder: (context, child) =>
                SkinTransitionOverlay(child: child!),
            home: const GreetingScreen(),
          );
        },
      ),
    );
  }
}
