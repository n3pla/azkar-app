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
          final inTelegram = telegramController.isInTelegram;
          final telegramTheme = inTelegram
              ? AppTheme.fromTelegram(
                  telegramController.themeParams,
                  telegramController.brightness,
                )
              : null;
          return MaterialApp(
            title: 'Azkar & Dhikr',
            theme: telegramTheme ?? AppTheme.light,
            darkTheme: telegramTheme ?? AppTheme.dark,
            themeMode: inTelegram
                ? (telegramController.brightness == Brightness.dark
                    ? ThemeMode.dark
                    : ThemeMode.light)
                : themeController.themeMode,
            locale: localeController.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            navigatorObservers: [telegramController.navigatorObserver],
            home: const GreetingScreen(),
          );
        },
      ),
    );
  }
}
