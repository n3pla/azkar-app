// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Muawiyah';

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
  String get navAzkar => 'Azkar';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navSearch => 'Search';

  @override
  String get navSettings => 'Settings';

  @override
  String get navBooks => 'Books';

  @override
  String get booksQuranSubtitle => '114 surahs';

  @override
  String get comingSoonLabel => 'Coming soon';

  @override
  String get showMoreLabel => 'Show hadith & details';

  @override
  String get showLessLabel => 'Hide details';

  @override
  String get hadithLabel => 'Hadith';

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
  String get locationTimeoutMessage =>
      'Getting your location is taking too long. Move near a window, or enter your location manually.';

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
      'This device has no compass sensor, so the needle can\'t move. The bearing above is calculated from your location.';

  @override
  String get qiblaLocatingMessage => 'Finding your location…';

  @override
  String get qiblaWaitingForCompass =>
      'Hold the phone flat and move it in a figure-eight to wake the compass.';

  @override
  String get settingsCalculationMethodHeader => 'Prayer Calculation Method';

  @override
  String get settingsAsrMethodHeader => 'Asr calculation';

  @override
  String get asrStandardLabel => 'Standard';

  @override
  String get asrStandardDescription => 'Shafi\'i, Maliki, Hanbali';

  @override
  String get asrHanafiLabel => 'Hanafi';

  @override
  String get asrHanafiDescription => 'Asr about an hour later';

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

  @override
  String get navPrayerTimes => 'Prayer Times';

  @override
  String get navStreak => 'Streak';

  @override
  String get categoriesTitle => 'Azkar Categories';

  @override
  String seeAllLabel(int count) {
    return 'See all $count';
  }

  @override
  String recitedCountLabel(int done, int total) {
    return '$done / $total recited';
  }

  @override
  String get nextPrayerEyebrow => 'NEXT PRAYER';

  @override
  String inDurationLabel(int hours, int minutes) {
    return 'in $hours hr $minutes min';
  }

  @override
  String inMinutesLabel(int minutes) {
    return 'in $minutes min';
  }

  @override
  String get openLabel => 'Open';

  @override
  String get passedLabel => 'Passed';

  @override
  String get nextLabel => 'Next';

  @override
  String get upcomingLabel => 'Upcoming';

  @override
  String streakRowLabel(int count) {
    return '$count-day streak';
  }

  @override
  String get streakKeepGoing => 'Keep it going';

  @override
  String get streakCurrentLabel => 'Current';

  @override
  String get streakBestLabel => 'Best';

  @override
  String get streakCompletionLabel => 'Completion';

  @override
  String get streakFullLabel => 'Full';

  @override
  String get streakPartialLabel => 'Partial';

  @override
  String get streakMissedLabel => 'Missed';

  @override
  String get streakDaysLabel => 'days';

  @override
  String get settingsAppearanceHeader => 'Appearance';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get skyFull => 'Living sky';

  @override
  String get skyFullDesc =>
      'Full sunrise and sunset colour, dawn purples and evening reds.';

  @override
  String get skyCalm => 'Calm sky';

  @override
  String get skyCalmDesc =>
      'The same light, without the reds and purples. Steel blue to pale gold.';

  @override
  String get skyWarm => 'Golden sky';

  @override
  String get skyWarmDesc =>
      'Amber sunrises and sundowns, honey at noon, warm charcoal at night.';

  @override
  String get settingsAccentHeader => 'Accent colour';

  @override
  String get accentCustomHue => 'Custom hue';

  @override
  String get accentDerivedTokens => 'Derived tokens';

  @override
  String get settingsPrayerSourceHeader => 'Prayer time source';

  @override
  String get prayerSourceOnline => 'Online';

  @override
  String get prayerSourceOffline => 'Offline';

  @override
  String get prayerSourceOnlineDescription =>
      'Fetched from an authentic internet source, matching official published schedules.';

  @override
  String get prayerSourceOfflineDescription =>
      'Calculated on-device with no network access. May be a few minutes off official times.';

  @override
  String get settingsRemindersHeader => 'Reminders';

  @override
  String get reminderMorningAzkar => 'Morning azkar';

  @override
  String get reminderEveningAzkar => 'Evening azkar';

  @override
  String get reminderPrayerTimes => 'Prayer times';

  @override
  String get qiblaFinderEyebrow => 'QIBLA FINDER';

  @override
  String get qiblaCalibratedLabel => 'CALIBRATED';

  @override
  String get qiblaFacingLabel => 'Facing the Qibla';

  @override
  String qiblaTurnLeftLabel(int degrees) {
    return 'Turn $degrees° left';
  }

  @override
  String qiblaTurnRightLabel(int degrees) {
    return 'Turn $degrees° right';
  }

  @override
  String get qiblaHeadingLabel => 'Heading';

  @override
  String get qiblaDistanceLabel => 'To Mecca';

  @override
  String qiblaDistanceKm(int km) {
    return '$km km';
  }

  @override
  String get qiblaShortLabel => 'Qibla';

  @override
  String get tasbihTargetLabel => 'Target';

  @override
  String get tasbihTapToCount => 'tap to count';

  @override
  String prayerTimesSubtitle(String city, String time) {
    return '$city · $time';
  }

  @override
  String get navQuran => 'Quran';

  @override
  String get quranTitle => 'Quran';

  @override
  String quranVersesLabel(int count) {
    return '$count verses';
  }

  @override
  String get quranMeccan => 'Meccan';

  @override
  String get quranMedinan => 'Medinan';

  @override
  String get quranContinueReadingLabel => 'Continue reading';

  @override
  String quranContinueReadingSubtitle(String surah, int verse) {
    return '$surah · Ayah $verse';
  }

  @override
  String get quranLoadErrorMessage =>
      'Couldn\'t load the Quran. Check your connection and try again.';

  @override
  String get quranPlayAyahTooltip => 'Play recitation';

  @override
  String get quranPauseAyahTooltip => 'Pause recitation';

  @override
  String get quranBookmarkAyahTooltip => 'Bookmark this ayah';

  @override
  String get tasbihTapAnywhere => 'Tap anywhere';

  @override
  String tasbihRoundLabel(int current, int total) {
    return 'Round $current of $total';
  }

  @override
  String get tasbihVibrationHint => 'Vibrates on every tap';

  @override
  String get beadDots => 'Dots';

  @override
  String get beadRings => 'Rings';

  @override
  String get beadPearls => 'Pearls';

  @override
  String get beadBars => 'Bars';

  @override
  String get settingsCountdownHeader => 'Countdown';

  @override
  String get countdownFormatCompact => '2h 36m';

  @override
  String get countdownFormatLong => '2 hours 36 minutes';

  @override
  String get unitHourShort => 'h';

  @override
  String get unitMinuteShort => 'm';

  @override
  String unitHourLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hours',
      one: 'hour',
    );
    return '$_temp0';
  }

  @override
  String unitMinuteLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes',
      one: 'minute',
    );
    return '$_temp0';
  }

  @override
  String untilPrayerLabel(String prayer) {
    return 'until $prayer';
  }

  @override
  String get nowLabel => 'Now';

  @override
  String get beginLabel => 'Begin';

  @override
  String get tasbihShortLabel => 'Tasbih';

  @override
  String tasbihTodayLabel(int count) {
    return '$count today';
  }

  @override
  String savedCountLabel(int count) {
    return '$count saved';
  }

  @override
  String get previousLabel => 'Previous';

  @override
  String get quranSearchHint => 'Search surah…';

  @override
  String get settingsLocationLabel => 'Location';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get quranTajweedTooltip => 'Tajweed colours';

  @override
  String get quranTypographyTooltip => 'Text size & font';

  @override
  String get quranTypographyTitle => 'Reading text';

  @override
  String get quranFontLabel => 'Arabic font';

  @override
  String get quranFontSizeLabel => 'Text size';

  @override
  String get quranWordByWordTooltip => 'Word by word';

  @override
  String get quranRecitationLoadErrorMessage =>
      'Couldn\'t load this recitation. Check your connection.';

  @override
  String get settingsQuranHeader => 'Quran';

  @override
  String get settingsReciterLabel => 'Reciter';

  @override
  String get settingsTajweedLabel => 'Tajweed colours';

  @override
  String get settingsWordByWordLabel => 'Word-by-word translation';

  @override
  String get backgroundSky => 'Live sky';

  @override
  String get backgroundBlack => 'Black';

  @override
  String get backgroundMidnight => 'Midnight';

  @override
  String get backgroundSand => 'Sand';

  @override
  String get backgroundOlive => 'Olive';

  @override
  String get backgroundPlum => 'Plum';

  @override
  String get backgroundRose => 'Rose';

  @override
  String get backgroundBlush => 'Blush';

  @override
  String get zakatTitle => 'Zakat';

  @override
  String get zakatEntrySubtitle => 'Nisab & calculator';

  @override
  String get zakatNisabHeader => 'Nisab threshold';

  @override
  String get zakatGoldNisab => 'Gold nisab';

  @override
  String get zakatSilverNisab => 'Silver nisab';

  @override
  String zakatNisabDetail(int grams, String price) {
    return '$grams g at $price / g';
  }

  @override
  String zakatPricesAsOf(String when) {
    return 'Metal prices as of $when';
  }

  @override
  String get zakatYourWealthHeader => 'Your wealth';

  @override
  String get zakatAssetsLabel => 'Zakatable assets';

  @override
  String get zakatAssetsHint => 'Cash, gold, silver, stocks, business goods';

  @override
  String get zakatLiabilitiesLabel => 'Liabilities';

  @override
  String get zakatLiabilitiesHint => 'Debts due now';

  @override
  String get zakatDueLabel => 'Zakat due (2.5%)';

  @override
  String get zakatNotDueLabel => 'Below nisab — no zakat due';

  @override
  String zakatSummary(String net, String nisab) {
    return 'Net wealth $net against a nisab of $nisab.';
  }

  @override
  String get zakatDisclaimer =>
      'A guide, not a fatwa: nisab is priced from live gold and silver, and scholars differ on which threshold and which assets apply. Ask a scholar for your situation.';

  @override
  String get zakatNoPricesMessage =>
      'Nisab is priced in live gold and silver, so this needs the internet once. Connect and try again — the last prices are then kept for offline use.';

  @override
  String get duasTitle => 'Duas';

  @override
  String get duasSubtitle => 'Supplications for every occasion';

  @override
  String get duasSearchHint => 'Search occasions…';

  @override
  String get hadithLibraryTitle => 'Hadith';

  @override
  String hadithLibrarySubtitle(int count) {
    return '$count collections, read offline';
  }

  @override
  String hadithCountLabel(int count) {
    return '$count hadith';
  }

  @override
  String get hadithFreeSpaceLabel => 'Free space';

  @override
  String hadithFreeSpaceConfirmMessage(String book) {
    return 'Free the space used by $book? It stays available offline and is prepared again next time you open it.';
  }

  @override
  String get hadithPrepareErrorMessage =>
      'Couldn\'t open this book. Try again.';

  @override
  String get hadithPreparingMessage => 'Preparing this book…';

  @override
  String get hadithSearchHint => 'Search this book…';

  @override
  String get hadithSearchNoResults => 'Nothing found.';

  @override
  String hadithChaptersLabel(int count) {
    return '$count chapters';
  }

  @override
  String hadithNumberLabel(String number) {
    return 'Hadith $number';
  }

  @override
  String get hadithGradeLabel => 'Grade';

  @override
  String get hadithReferenceLabel => 'Reference';

  @override
  String get hadithExplanationLabel => 'Explanation';

  @override
  String get cancelLabel => 'Cancel';

  @override
  String get hadithAttribution => 'Text from Tohed (en.tohed.com)';

  @override
  String get quranTajweedLegendTooltip => 'Colour key';

  @override
  String get quranTajweedLegendTitle => 'Tajweed colour key';

  @override
  String get quranTajweedLegendNote =>
      'A rule colours every letter it acts on — including the letter a nūn or tanwīn hides into or merges with, which is why the next word can begin in the same colour. Colours follow quran.com, lightened only enough to stay readable on a dark page.';

  @override
  String get quranHighlightWordsLabel => 'Highlight words while playing';

  @override
  String get quranHighlightAccuracyNote =>
      'Word timings come from QUL and are not equally precise for every reciter. If the highlight drifts, switch it off — playback still moves ayah by ayah.';

  @override
  String get quranTranslationLabel => 'Translation';

  @override
  String get quranTranslationSearchHint => 'Search language or translator…';

  @override
  String get quranTranslationLoadErrorMessage =>
      'Couldn\'t load the translation list. Check your connection.';

  @override
  String get quranAyahSearchHint => 'Search surah, ayah or meaning…';

  @override
  String get quranSearchSurahsTab => 'Surahs';

  @override
  String get quranSearchAyahsTab => 'Ayahs';

  @override
  String get quranSearchAyahsEmpty => 'Nothing found. Try fewer words.';

  @override
  String get quranSearchAyahsHint =>
      'Type a word from the Arabic or the translation.';

  @override
  String get hadithChaptersTooltip => 'Chapters';

  @override
  String get hadithReadAllLabel => 'Read all';

  @override
  String get hadithChaptersTitle => 'Chapters';

  @override
  String get duasMachineTranslationNote =>
      'Translated automatically. The Arabic is the source; the English is the reference translation.';

  @override
  String get settingsDisclaimer =>
      'Any resemblance in design, naming or features to other apps or websites is coincidental — this app\'s design and code were researched and built with AI assistance.';

  @override
  String get machineTranslationNote =>
      'Translated automatically. The Arabic narration is the source.';

  @override
  String get quranPaletteMushaf => 'Mushaf colours';

  @override
  String get quranPaletteQul => 'Rule colours';

  @override
  String get azkarDetailsHint =>
      'The narration this dhikr comes from, and its reference.';
}
