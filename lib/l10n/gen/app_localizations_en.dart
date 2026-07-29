// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Azkar & Dhikr';

  @override
  String get tasbihCounterTitle => 'Tasbih Counter';

  @override
  String get tasbihCounterSubtitle => 'Free dhikr counter with haptic feedback';

  @override
  String get azkarCategoriesHeader => 'Azkar Categories';

  @override
  String azkarCountLabel(int count) {
    return '$count azkar';
  }

  @override
  String get doneLabel => 'Done';

  @override
  String itemsLeftLabel(int count) {
    return '$count left';
  }

  @override
  String get resetTooltip => 'Reset';

  @override
  String get categoryTitleMorning => 'Morning Azkar';

  @override
  String get categoryTitleEvening => 'Evening Azkar';

  @override
  String get categoryTitleAfterPrayer => 'After Prayer';

  @override
  String get categoryTitleBeforeSleep => 'Before Sleep';

  @override
  String get navHome => 'Home';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navSearch => 'Search';

  @override
  String get navSettings => 'Settings';

  @override
  String get comingSoonLabel => 'Coming soon';

  @override
  String get showMoreLabel => 'Show hadith & details';

  @override
  String get showLessLabel => 'Hide details';

  @override
  String get hadithLabel => 'Hadith';

  @override
  String get virtueLabel => 'Virtue';

  @override
  String get referenceLabel => 'Reference';

  @override
  String get settingsLanguageHeader => 'Language';

  @override
  String hijriDateLabel(int day, String month, int year) {
    return '$day $month $year AH';
  }

  @override
  String prayerNextLabel(String prayer, String time) {
    return 'Next: $prayer — $time';
  }

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get locationServiceDisabledMessage =>
      'Location services are turned off. Enable them to see prayer times and Qibla direction.';

  @override
  String get locationPermissionDeniedMessage =>
      'Location permission is needed to show prayer times and Qibla direction.';

  @override
  String get locationGenericErrorMessage =>
      'Couldn\'t get your location. Please try again.';

  @override
  String get retryLabel => 'Retry';

  @override
  String get qiblaTitle => 'Qibla Direction';

  @override
  String get qiblaEntrySubtitle => 'Find the direction to the Kaaba';

  @override
  String qiblaBearingLabel(int degrees) {
    return '$degrees° from North';
  }

  @override
  String get qiblaCompassUnavailable =>
      'A live compass isn\'t available on this device or browser. Here\'s the calculated direction based on your location:';

  @override
  String get qiblaEnableCompassButton => 'Enable compass';

  @override
  String get settingsCalculationMethodHeader => 'Prayer Calculation Method';

  @override
  String get settingsThemeHeader => 'Theme';

  @override
  String get themeSkinStone => 'Stone';

  @override
  String get themeSkinRose => 'Rose';

  @override
  String get themeSkinDark => 'Dark Gold';

  @override
  String get enterLocationManuallyButton => 'Enter location manually';

  @override
  String get manualLocationTitle => 'Enter Location Manually';

  @override
  String get manualLocationDescription =>
      'Enter your coordinates to see prayer times and Qibla direction without GPS. You can find these by searching your city on Google Maps.';

  @override
  String get manualLocationLatitudeLabel => 'Latitude';

  @override
  String get manualLocationLongitudeLabel => 'Longitude';

  @override
  String get manualLocationSaveButton => 'Save';

  @override
  String get manualLocationInvalidMessage =>
      'Enter valid coordinates (latitude -90 to 90, longitude -180 to 180).';

  @override
  String get favoritesEmptyMessage =>
      'No favorites yet. Tap the heart icon on any dhikr to add it here.';

  @override
  String get searchHintText => 'Search azkar';

  @override
  String get searchPromptMessage => 'Type to search across all azkar';

  @override
  String get searchNoResultsMessage => 'No matching azkar found';
}
