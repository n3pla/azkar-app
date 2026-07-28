import '../l10n/gen/app_localizations.dart';

String categoryDisplayTitle(AppLocalizations l10n, String categoryId) {
  switch (categoryId) {
    case 'morning':
      return l10n.categoryTitleMorning;
    case 'evening':
      return l10n.categoryTitleEvening;
    case 'after_prayer':
      return l10n.categoryTitleAfterPrayer;
    case 'before_sleep':
      return l10n.categoryTitleBeforeSleep;
    default:
      return categoryId;
  }
}
