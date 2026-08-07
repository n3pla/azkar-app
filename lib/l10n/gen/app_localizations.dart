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
  /// **'Muawiyah'**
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

  /// No description provided for @navAzkar.
  ///
  /// In en, this message translates to:
  /// **'Azkar'**
  String get navAzkar;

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

  /// No description provided for @navBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get navBooks;

  /// No description provided for @booksQuranSubtitle.
  ///
  /// In en, this message translates to:
  /// **'114 surahs'**
  String get booksQuranSubtitle;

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

  /// No description provided for @locationTimeoutMessage.
  ///
  /// In en, this message translates to:
  /// **'Getting your location is taking too long. Move near a window, or enter your location manually.'**
  String get locationTimeoutMessage;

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
  /// **'This device has no compass sensor, so the needle can\'t move. The bearing above is calculated from your location.'**
  String get qiblaCompassUnavailable;

  /// No description provided for @qiblaLocatingMessage.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get qiblaLocatingMessage;

  /// No description provided for @qiblaWaitingForCompass.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone flat and move it in a figure-eight to wake the compass.'**
  String get qiblaWaitingForCompass;

  /// No description provided for @settingsCalculationMethodHeader.
  ///
  /// In en, this message translates to:
  /// **'Prayer Calculation Method'**
  String get settingsCalculationMethodHeader;

  /// No description provided for @settingsAsrMethodHeader.
  ///
  /// In en, this message translates to:
  /// **'Asr calculation'**
  String get settingsAsrMethodHeader;

  /// No description provided for @asrStandardLabel.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get asrStandardLabel;

  /// No description provided for @asrStandardDescription.
  ///
  /// In en, this message translates to:
  /// **'Shafi\'i, Maliki, Hanbali'**
  String get asrStandardDescription;

  /// No description provided for @asrHanafiLabel.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get asrHanafiLabel;

  /// No description provided for @asrHanafiDescription.
  ///
  /// In en, this message translates to:
  /// **'Asr about an hour later'**
  String get asrHanafiDescription;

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

  /// No description provided for @skyFull.
  ///
  /// In en, this message translates to:
  /// **'Living sky'**
  String get skyFull;

  /// No description provided for @skyFullDesc.
  ///
  /// In en, this message translates to:
  /// **'Full sunrise and sunset colour, dawn purples and evening reds.'**
  String get skyFullDesc;

  /// No description provided for @skyCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm sky'**
  String get skyCalm;

  /// No description provided for @skyCalmDesc.
  ///
  /// In en, this message translates to:
  /// **'The same light, without the reds and purples. Steel blue to pale gold.'**
  String get skyCalmDesc;

  /// No description provided for @skyWarm.
  ///
  /// In en, this message translates to:
  /// **'Golden sky'**
  String get skyWarm;

  /// No description provided for @skyWarmDesc.
  ///
  /// In en, this message translates to:
  /// **'Amber sunrises and sundowns, honey at noon, warm charcoal at night.'**
  String get skyWarmDesc;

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

  /// No description provided for @navQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get navQuran;

  /// No description provided for @quranTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get quranTitle;

  /// No description provided for @quranVersesLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} verses'**
  String quranVersesLabel(int count);

  /// No description provided for @quranMeccan.
  ///
  /// In en, this message translates to:
  /// **'Meccan'**
  String get quranMeccan;

  /// No description provided for @quranMedinan.
  ///
  /// In en, this message translates to:
  /// **'Medinan'**
  String get quranMedinan;

  /// No description provided for @quranContinueReadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get quranContinueReadingLabel;

  /// No description provided for @quranContinueReadingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{surah} · Ayah {verse}'**
  String quranContinueReadingSubtitle(String surah, int verse);

  /// No description provided for @quranLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the Quran. Check your connection and try again.'**
  String get quranLoadErrorMessage;

  /// No description provided for @quranPlayAyahTooltip.
  ///
  /// In en, this message translates to:
  /// **'Play recitation'**
  String get quranPlayAyahTooltip;

  /// No description provided for @quranPauseAyahTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pause recitation'**
  String get quranPauseAyahTooltip;

  /// No description provided for @quranBookmarkAyahTooltip.
  ///
  /// In en, this message translates to:
  /// **'Bookmark this ayah'**
  String get quranBookmarkAyahTooltip;

  /// No description provided for @tasbihTapAnywhere.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere'**
  String get tasbihTapAnywhere;

  /// No description provided for @tasbihRoundLabel.
  ///
  /// In en, this message translates to:
  /// **'Round {current} of {total}'**
  String tasbihRoundLabel(int current, int total);

  /// No description provided for @tasbihVibrationHint.
  ///
  /// In en, this message translates to:
  /// **'Vibrates on every tap'**
  String get tasbihVibrationHint;

  /// No description provided for @beadDots.
  ///
  /// In en, this message translates to:
  /// **'Dots'**
  String get beadDots;

  /// No description provided for @beadRings.
  ///
  /// In en, this message translates to:
  /// **'Rings'**
  String get beadRings;

  /// No description provided for @beadPearls.
  ///
  /// In en, this message translates to:
  /// **'Pearls'**
  String get beadPearls;

  /// No description provided for @beadBars.
  ///
  /// In en, this message translates to:
  /// **'Bars'**
  String get beadBars;

  /// No description provided for @settingsCountdownHeader.
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get settingsCountdownHeader;

  /// No description provided for @countdownFormatCompact.
  ///
  /// In en, this message translates to:
  /// **'2h 36m'**
  String get countdownFormatCompact;

  /// No description provided for @countdownFormatLong.
  ///
  /// In en, this message translates to:
  /// **'2 hours 36 minutes'**
  String get countdownFormatLong;

  /// No description provided for @unitHourShort.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get unitHourShort;

  /// No description provided for @unitMinuteShort.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get unitMinuteShort;

  /// No description provided for @unitHourLong.
  ///
  /// In en, this message translates to:
  /// **'{count,plural,one{hour}other{hours}}'**
  String unitHourLong(int count);

  /// No description provided for @unitMinuteLong.
  ///
  /// In en, this message translates to:
  /// **'{count,plural,one{minute}other{minutes}}'**
  String unitMinuteLong(int count);

  /// No description provided for @untilPrayerLabel.
  ///
  /// In en, this message translates to:
  /// **'until {prayer}'**
  String untilPrayerLabel(String prayer);

  /// No description provided for @nowLabel.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get nowLabel;

  /// No description provided for @beginLabel.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get beginLabel;

  /// No description provided for @tasbihShortLabel.
  ///
  /// In en, this message translates to:
  /// **'Tasbih'**
  String get tasbihShortLabel;

  /// No description provided for @tasbihTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} today'**
  String tasbihTodayLabel(int count);

  /// No description provided for @savedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} saved'**
  String savedCountLabel(int count);

  /// No description provided for @previousLabel.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousLabel;

  /// No description provided for @quranSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search surah…'**
  String get quranSearchHint;

  /// No description provided for @settingsLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get settingsLocationLabel;

  /// No description provided for @settingsVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersionLabel;

  /// No description provided for @quranTajweedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colours'**
  String get quranTajweedTooltip;

  /// No description provided for @quranTypographyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Text size & font'**
  String get quranTypographyTooltip;

  /// No description provided for @quranTypographyTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading text'**
  String get quranTypographyTitle;

  /// No description provided for @quranFontLabel.
  ///
  /// In en, this message translates to:
  /// **'Arabic font'**
  String get quranFontLabel;

  /// No description provided for @quranFontSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get quranFontSizeLabel;

  /// No description provided for @quranWordByWordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Word by word'**
  String get quranWordByWordTooltip;

  /// No description provided for @quranRecitationLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this recitation. Check your connection.'**
  String get quranRecitationLoadErrorMessage;

  /// No description provided for @settingsQuranHeader.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get settingsQuranHeader;

  /// No description provided for @settingsReciterLabel.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get settingsReciterLabel;

  /// No description provided for @settingsTajweedLabel.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colours'**
  String get settingsTajweedLabel;

  /// No description provided for @settingsWordByWordLabel.
  ///
  /// In en, this message translates to:
  /// **'Word-by-word translation'**
  String get settingsWordByWordLabel;

  /// No description provided for @backgroundSky.
  ///
  /// In en, this message translates to:
  /// **'Live sky'**
  String get backgroundSky;

  /// No description provided for @backgroundBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get backgroundBlack;

  /// No description provided for @backgroundMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get backgroundMidnight;

  /// No description provided for @backgroundSand.
  ///
  /// In en, this message translates to:
  /// **'Sand'**
  String get backgroundSand;

  /// No description provided for @backgroundOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get backgroundOlive;

  /// No description provided for @backgroundPlum.
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get backgroundPlum;

  /// No description provided for @backgroundRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get backgroundRose;

  /// No description provided for @backgroundBlush.
  ///
  /// In en, this message translates to:
  /// **'Blush'**
  String get backgroundBlush;

  /// No description provided for @zakatTitle.
  ///
  /// In en, this message translates to:
  /// **'Zakat'**
  String get zakatTitle;

  /// No description provided for @zakatEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nisab & calculator'**
  String get zakatEntrySubtitle;

  /// No description provided for @zakatNisabHeader.
  ///
  /// In en, this message translates to:
  /// **'Nisab threshold'**
  String get zakatNisabHeader;

  /// No description provided for @zakatGoldNisab.
  ///
  /// In en, this message translates to:
  /// **'Gold nisab'**
  String get zakatGoldNisab;

  /// No description provided for @zakatSilverNisab.
  ///
  /// In en, this message translates to:
  /// **'Silver nisab'**
  String get zakatSilverNisab;

  /// No description provided for @zakatNisabDetail.
  ///
  /// In en, this message translates to:
  /// **'{grams} g at {price} / g'**
  String zakatNisabDetail(int grams, String price);

  /// No description provided for @zakatPricesAsOf.
  ///
  /// In en, this message translates to:
  /// **'Metal prices as of {when}'**
  String zakatPricesAsOf(String when);

  /// No description provided for @zakatYourWealthHeader.
  ///
  /// In en, this message translates to:
  /// **'Your wealth'**
  String get zakatYourWealthHeader;

  /// No description provided for @zakatAssetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Zakatable assets'**
  String get zakatAssetsLabel;

  /// No description provided for @zakatAssetsHint.
  ///
  /// In en, this message translates to:
  /// **'Cash, gold, silver, stocks, business goods'**
  String get zakatAssetsHint;

  /// No description provided for @zakatLiabilitiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get zakatLiabilitiesLabel;

  /// No description provided for @zakatLiabilitiesHint.
  ///
  /// In en, this message translates to:
  /// **'Debts due now'**
  String get zakatLiabilitiesHint;

  /// No description provided for @zakatDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Zakat due (2.5%)'**
  String get zakatDueLabel;

  /// No description provided for @zakatNotDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Below nisab — no zakat due'**
  String get zakatNotDueLabel;

  /// No description provided for @zakatSummary.
  ///
  /// In en, this message translates to:
  /// **'Net wealth {net} against a nisab of {nisab}.'**
  String zakatSummary(String net, String nisab);

  /// No description provided for @zakatDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'A guide, not a fatwa: nisab is priced from live gold and silver, and scholars differ on which threshold and which assets apply. Ask a scholar for your situation.'**
  String get zakatDisclaimer;

  /// No description provided for @zakatNoPricesMessage.
  ///
  /// In en, this message translates to:
  /// **'Nisab is priced in live gold and silver, so this needs the internet once. Connect and try again — the last prices are then kept for offline use.'**
  String get zakatNoPricesMessage;

  /// No description provided for @duasTitle.
  ///
  /// In en, this message translates to:
  /// **'Duas'**
  String get duasTitle;

  /// No description provided for @duasSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Supplications for every occasion'**
  String get duasSubtitle;

  /// No description provided for @duasSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search occasions…'**
  String get duasSearchHint;

  /// No description provided for @hadithLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get hadithLibraryTitle;

  /// No description provided for @hadithLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} collections, read offline'**
  String hadithLibrarySubtitle(int count);

  /// No description provided for @hadithCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} hadith'**
  String hadithCountLabel(int count);

  /// No description provided for @hadithFreeSpaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Free space'**
  String get hadithFreeSpaceLabel;

  /// No description provided for @hadithFreeSpaceConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Free the space used by {book}? It stays available offline and is prepared again next time you open it.'**
  String hadithFreeSpaceConfirmMessage(String book);

  /// No description provided for @hadithPrepareErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this book. Try again.'**
  String get hadithPrepareErrorMessage;

  /// No description provided for @hadithPreparingMessage.
  ///
  /// In en, this message translates to:
  /// **'Preparing this book…'**
  String get hadithPreparingMessage;

  /// No description provided for @hadithSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search this book…'**
  String get hadithSearchHint;

  /// No description provided for @hadithSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get hadithSearchNoResults;

  /// No description provided for @hadithChaptersLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} chapters'**
  String hadithChaptersLabel(int count);

  /// No description provided for @hadithNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Hadith {number}'**
  String hadithNumberLabel(String number);

  /// No description provided for @hadithGradeLabel.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get hadithGradeLabel;

  /// No description provided for @hadithReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get hadithReferenceLabel;

  /// No description provided for @hadithExplanationLabel.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get hadithExplanationLabel;

  /// No description provided for @cancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelLabel;

  /// No description provided for @hadithAttribution.
  ///
  /// In en, this message translates to:
  /// **'Text from Tohed (en.tohed.com)'**
  String get hadithAttribution;

  /// No description provided for @quranTajweedLegendTooltip.
  ///
  /// In en, this message translates to:
  /// **'Colour key'**
  String get quranTajweedLegendTooltip;

  /// No description provided for @quranTajweedLegendTitle.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colour key'**
  String get quranTajweedLegendTitle;

  /// No description provided for @quranTajweedLegendNote.
  ///
  /// In en, this message translates to:
  /// **'A rule colours every letter it acts on — including the letter a nūn or tanwīn hides into or merges with, which is why the next word can begin in the same colour. Colours follow quran.com, lightened only enough to stay readable on a dark page.'**
  String get quranTajweedLegendNote;

  /// No description provided for @quranHighlightWordsLabel.
  ///
  /// In en, this message translates to:
  /// **'Highlight words while playing'**
  String get quranHighlightWordsLabel;

  /// No description provided for @quranHighlightAccuracyNote.
  ///
  /// In en, this message translates to:
  /// **'Word timings come from QUL and are not equally precise for every reciter. If the highlight drifts, switch it off — playback still moves ayah by ayah.'**
  String get quranHighlightAccuracyNote;

  /// No description provided for @quranTranslationLabel.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get quranTranslationLabel;

  /// No description provided for @quranTranslationSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search language or translator…'**
  String get quranTranslationSearchHint;

  /// No description provided for @quranTranslationLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the translation list. Check your connection.'**
  String get quranTranslationLoadErrorMessage;

  /// No description provided for @quranAyahSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search surah, ayah or meaning…'**
  String get quranAyahSearchHint;

  /// No description provided for @quranSearchSurahsTab.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get quranSearchSurahsTab;

  /// No description provided for @quranSearchAyahsTab.
  ///
  /// In en, this message translates to:
  /// **'Ayahs'**
  String get quranSearchAyahsTab;

  /// No description provided for @quranSearchAyahsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Try fewer words.'**
  String get quranSearchAyahsEmpty;

  /// No description provided for @quranSearchAyahsHint.
  ///
  /// In en, this message translates to:
  /// **'Type a word from the Arabic or the translation.'**
  String get quranSearchAyahsHint;

  /// No description provided for @hadithChaptersTooltip.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get hadithChaptersTooltip;

  /// No description provided for @hadithReadAllLabel.
  ///
  /// In en, this message translates to:
  /// **'Read all'**
  String get hadithReadAllLabel;

  /// No description provided for @hadithChaptersTitle.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get hadithChaptersTitle;

  /// No description provided for @duasMachineTranslationNote.
  ///
  /// In en, this message translates to:
  /// **'Translated automatically. The Arabic is the source; the English is the reference translation.'**
  String get duasMachineTranslationNote;

  /// No description provided for @settingsDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Any resemblance in design, naming or features to other apps or websites is coincidental — this app\'s design and code were researched and built with AI assistance.'**
  String get settingsDisclaimer;

  /// No description provided for @machineTranslationNote.
  ///
  /// In en, this message translates to:
  /// **'Translated automatically. The Arabic narration is the source.'**
  String get machineTranslationNote;

  /// No description provided for @quranPaletteMushaf.
  ///
  /// In en, this message translates to:
  /// **'Mushaf colours'**
  String get quranPaletteMushaf;

  /// No description provided for @quranPaletteQul.
  ///
  /// In en, this message translates to:
  /// **'Rule colours'**
  String get quranPaletteQul;

  /// No description provided for @azkarDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'The narration this dhikr comes from, and its reference.'**
  String get azkarDetailsHint;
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
