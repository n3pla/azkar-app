import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Azkar & Dhikr'**
  String get appTitle;

  /// No description provided for @tasbihCounterTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasbih Counter'**
  String get tasbihCounterTitle;

  /// No description provided for @tasbihCounterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Free dhikr counter with haptic feedback'**
  String get tasbihCounterSubtitle;

  /// No description provided for @azkarCategoriesHeader.
  ///
  /// In en, this message translates to:
  /// **'Azkar Categories'**
  String get azkarCategoriesHeader;

  /// No description provided for @azkarCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} azkar'**
  String azkarCountLabel(int count);

  /// No description provided for @doneLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneLabel;

  /// No description provided for @itemsLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String itemsLeftLabel(int count);

  /// No description provided for @resetTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetTooltip;

  /// No description provided for @categoryTitleMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning Azkar'**
  String get categoryTitleMorning;

  /// No description provided for @categoryTitleEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening Azkar'**
  String get categoryTitleEvening;

  /// No description provided for @categoryTitleAfterPrayer.
  ///
  /// In en, this message translates to:
  /// **'After Prayer'**
  String get categoryTitleAfterPrayer;

  /// No description provided for @categoryTitleBeforeSleep.
  ///
  /// In en, this message translates to:
  /// **'Before Sleep'**
  String get categoryTitleBeforeSleep;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get navFavorites;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @comingSoonLabel.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonLabel;

  /// No description provided for @showMoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Show hadith & details'**
  String get showMoreLabel;

  /// No description provided for @showLessLabel.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get showLessLabel;

  /// No description provided for @hadithLabel.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get hadithLabel;

  /// No description provided for @virtueLabel.
  ///
  /// In en, this message translates to:
  /// **'Virtue'**
  String get virtueLabel;

  /// No description provided for @referenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get referenceLabel;

  /// No description provided for @settingsLanguageHeader.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageHeader;

  /// No description provided for @hijriDateLabel.
  ///
  /// In en, this message translates to:
  /// **'{day} {month} {year} AH'**
  String hijriDateLabel(int day, String month, int year);

  /// No description provided for @prayerNextLabel.
  ///
  /// In en, this message translates to:
  /// **'Next: {prayer} — {time}'**
  String prayerNextLabel(String prayer, String time);

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @locationServiceDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off. Enable them to see prayer times and Qibla direction.'**
  String get locationServiceDisabledMessage;

  /// No description provided for @locationPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Location permission is needed to show prayer times and Qibla direction.'**
  String get locationPermissionDeniedMessage;

  /// No description provided for @locationGenericErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Please try again.'**
  String get locationGenericErrorMessage;

  /// No description provided for @retryLabel.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryLabel;

  /// No description provided for @qiblaTitle.
  ///
  /// In en, this message translates to:
  /// **'Qibla Direction'**
  String get qiblaTitle;

  /// No description provided for @qiblaEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find the direction to the Kaaba'**
  String get qiblaEntrySubtitle;

  /// No description provided for @qiblaBearingLabel.
  ///
  /// In en, this message translates to:
  /// **'{degrees}° from North'**
  String qiblaBearingLabel(int degrees);

  /// No description provided for @qiblaCompassUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A live compass isn\'t available on this device or browser. Here\'s the calculated direction based on your location:'**
  String get qiblaCompassUnavailable;

  /// No description provided for @qiblaEnableCompassButton.
  ///
  /// In en, this message translates to:
  /// **'Enable compass'**
  String get qiblaEnableCompassButton;

  /// No description provided for @settingsCalculationMethodHeader.
  ///
  /// In en, this message translates to:
  /// **'Prayer Calculation Method'**
  String get settingsCalculationMethodHeader;

  /// No description provided for @settingsThemeHeader.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeHeader;

  /// No description provided for @themeSkinStone.
  ///
  /// In en, this message translates to:
  /// **'Stone'**
  String get themeSkinStone;

  /// No description provided for @themeSkinRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get themeSkinRose;

  /// No description provided for @themeSkinDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Gold'**
  String get themeSkinDark;

  /// No description provided for @enterLocationManuallyButton.
  ///
  /// In en, this message translates to:
  /// **'Enter location manually'**
  String get enterLocationManuallyButton;

  /// No description provided for @manualLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Location Manually'**
  String get manualLocationTitle;

  /// No description provided for @manualLocationDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter your coordinates to see prayer times and Qibla direction without GPS. You can find these by searching your city on Google Maps.'**
  String get manualLocationDescription;

  /// No description provided for @manualLocationLatitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get manualLocationLatitudeLabel;

  /// No description provided for @manualLocationLongitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get manualLocationLongitudeLabel;

  /// No description provided for @manualLocationSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get manualLocationSaveButton;

  /// No description provided for @manualLocationInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter valid coordinates (latitude -90 to 90, longitude -180 to 180).'**
  String get manualLocationInvalidMessage;

  /// No description provided for @favoritesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet. Tap the heart icon on any dhikr to add it here.'**
  String get favoritesEmptyMessage;

  /// No description provided for @searchHintText.
  ///
  /// In en, this message translates to:
  /// **'Search azkar'**
  String get searchHintText;

  /// No description provided for @searchPromptMessage.
  ///
  /// In en, this message translates to:
  /// **'Type to search across all azkar'**
  String get searchPromptMessage;

  /// No description provided for @searchNoResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'No matching azkar found'**
  String get searchNoResultsMessage;

  /// No description provided for @navPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get navPrayerTimes;

  /// No description provided for @navStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get navStreak;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Azkar Categories'**
  String get categoriesTitle;

  /// No description provided for @seeAllLabel.
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String seeAllLabel(int count);

  /// No description provided for @recitedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} recited'**
  String recitedCountLabel(int done, int total);

  /// No description provided for @nextPrayerEyebrow.
  ///
  /// In en, this message translates to:
  /// **'NEXT PRAYER'**
  String get nextPrayerEyebrow;

  /// No description provided for @inDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'in {hours} hr {minutes} min'**
  String inDurationLabel(int hours, int minutes);

  /// No description provided for @inMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'in {minutes} min'**
  String inMinutesLabel(int minutes);

  /// No description provided for @openLabel.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openLabel;

  /// No description provided for @passedLabel.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get passedLabel;

  /// No description provided for @nextLabel.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextLabel;

  /// No description provided for @upcomingLabel.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcomingLabel;

  /// No description provided for @streakRowLabel.
  ///
  /// In en, this message translates to:
  /// **'{count}-day streak'**
  String streakRowLabel(int count);

  /// No description provided for @streakKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep it going'**
  String get streakKeepGoing;

  /// No description provided for @streakCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get streakCurrentLabel;

  /// No description provided for @streakBestLabel.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get streakBestLabel;

  /// No description provided for @streakCompletionLabel.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get streakCompletionLabel;

  /// No description provided for @streakFullLabel.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get streakFullLabel;

  /// No description provided for @streakPartialLabel.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get streakPartialLabel;

  /// No description provided for @streakMissedLabel.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get streakMissedLabel;

  /// No description provided for @streakDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get streakDaysLabel;

  /// No description provided for @settingsAppearanceHeader.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceHeader;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @settingsAccentHeader.
  ///
  /// In en, this message translates to:
  /// **'Accent colour'**
  String get settingsAccentHeader;

  /// No description provided for @accentCustomHue.
  ///
  /// In en, this message translates to:
  /// **'Custom hue'**
  String get accentCustomHue;

  /// No description provided for @accentDerivedTokens.
  ///
  /// In en, this message translates to:
  /// **'Derived tokens'**
  String get accentDerivedTokens;

  /// No description provided for @settingsPrayerSourceHeader.
  ///
  /// In en, this message translates to:
  /// **'Prayer time source'**
  String get settingsPrayerSourceHeader;

  /// No description provided for @prayerSourceOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get prayerSourceOnline;

  /// No description provided for @prayerSourceOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get prayerSourceOffline;

  /// No description provided for @prayerSourceOnlineDescription.
  ///
  /// In en, this message translates to:
  /// **'Fetched from an authentic internet source, matching official published schedules.'**
  String get prayerSourceOnlineDescription;

  /// No description provided for @prayerSourceOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Calculated on-device with no network access. May be a few minutes off official times.'**
  String get prayerSourceOfflineDescription;

  /// No description provided for @settingsRemindersHeader.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsRemindersHeader;

  /// No description provided for @reminderMorningAzkar.
  ///
  /// In en, this message translates to:
  /// **'Morning azkar'**
  String get reminderMorningAzkar;

  /// No description provided for @reminderEveningAzkar.
  ///
  /// In en, this message translates to:
  /// **'Evening azkar'**
  String get reminderEveningAzkar;

  /// No description provided for @reminderPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get reminderPrayerTimes;

  /// No description provided for @qiblaFinderEyebrow.
  ///
  /// In en, this message translates to:
  /// **'QIBLA FINDER'**
  String get qiblaFinderEyebrow;

  /// No description provided for @qiblaCalibratedLabel.
  ///
  /// In en, this message translates to:
  /// **'CALIBRATED'**
  String get qiblaCalibratedLabel;

  /// No description provided for @qiblaFacingLabel.
  ///
  /// In en, this message translates to:
  /// **'Facing the Qibla'**
  String get qiblaFacingLabel;

  /// No description provided for @qiblaTurnLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'Turn {degrees}° left'**
  String qiblaTurnLeftLabel(int degrees);

  /// No description provided for @qiblaTurnRightLabel.
  ///
  /// In en, this message translates to:
  /// **'Turn {degrees}° right'**
  String qiblaTurnRightLabel(int degrees);

  /// No description provided for @qiblaHeadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get qiblaHeadingLabel;

  /// No description provided for @qiblaDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'To Mecca'**
  String get qiblaDistanceLabel;

  /// No description provided for @qiblaDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String qiblaDistanceKm(int km);

  /// No description provided for @qiblaShortLabel.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qiblaShortLabel;

  /// No description provided for @tasbihTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get tasbihTargetLabel;

  /// No description provided for @tasbihTapToCount.
  ///
  /// In en, this message translates to:
  /// **'tap to count'**
  String get tasbihTapToCount;

  /// No description provided for @prayerTimesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{city} · {time}'**
  String prayerTimesSubtitle(String city, String time);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
