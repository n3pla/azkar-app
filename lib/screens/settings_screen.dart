import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/locale_controller.dart';
import '../controllers/prayer_settings_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/prayer_time_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _languages = [
    (code: 'en', nativeName: 'English'),
    (code: 'ar', nativeName: 'العربية'),
    (code: 'ru', nativeName: 'Русский'),
  ];

  // Calculation-method organization names are proper nouns, kept as-is
  // regardless of app locale, same as the language names above.
  static const _calculationMethodNames = {
    PrayerCalculationMethod.muslimWorldLeague: 'Muslim World League',
    PrayerCalculationMethod.egyptian: 'Egyptian General Authority',
    PrayerCalculationMethod.karachi: 'University of Islamic Sciences, Karachi',
    PrayerCalculationMethod.ummAlQura: 'Umm al-Qura University, Makkah',
    PrayerCalculationMethod.dubai: 'Dubai',
    PrayerCalculationMethod.qatar: 'Qatar',
    PrayerCalculationMethod.kuwait: 'Kuwait',
    PrayerCalculationMethod.moonsightingCommittee: 'Moonsighting Committee Worldwide',
    PrayerCalculationMethod.singapore: 'Singapore',
    PrayerCalculationMethod.turkiye: 'Türkiye (Diyanet)',
    PrayerCalculationMethod.tehran: 'Institute of Geophysics, Tehran',
    PrayerCalculationMethod.northAmerica: 'ISNA (North America)',
    PrayerCalculationMethod.morocco: 'Morocco',
    PrayerCalculationMethod.russiaAndKazakhstan: 'Russia / Kazakhstan (DUM)',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentCode = context.watch<LocaleController>().locale.languageCode;
    final currentMethod = context.watch<PrayerSettingsController>().method;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            l10n.settingsLanguageHeader,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        for (final language in _languages)
          ListTile(
            title: Text(language.nativeName),
            trailing: currentCode == language.code
                ? Icon(
                    Icons.check_circle,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : null,
            onTap: () => context.read<LocaleController>().setLocale(
              Locale(language.code),
            ),
          ),
        const Divider(height: 24),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            l10n.settingsCalculationMethodHeader,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        for (final method in PrayerCalculationMethod.values)
          ListTile(
            title: Text(_calculationMethodNames[method]!),
            trailing: currentMethod == method
                ? Icon(
                    Icons.check_circle,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : null,
            onTap: () =>
                context.read<PrayerSettingsController>().setMethod(method),
          ),
      ],
    );
  }
}
