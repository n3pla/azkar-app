import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../services/hijri_calendar.dart';

class HijriDateCard extends StatelessWidget {
  const HijriDateCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final hijri = hijriFromGregorian(DateTime.now());
    final monthName = hijriMonthName(hijri.month, langCode);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Text(
              l10n.hijriDateLabel(hijri.day, monthName, hijri.year),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
