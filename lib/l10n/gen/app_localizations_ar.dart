// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'معاوية';

  @override
  String get tasbihCounterTitle => 'عداد التسبيح';

  @override
  String get tasbihCounterSubtitle => 'عداد تسبيح حر مع استجابة اهتزازية';

  @override
  String get azkarCategoriesHeader => 'فئات الأذكار';

  @override
  String azkarCountLabel(int count) {
    return '$count ذكر';
  }

  @override
  String get doneLabel => 'تم';

  @override
  String itemsLeftLabel(int count) {
    return 'الباقي $count';
  }

  @override
  String get resetTooltip => 'إعادة تعيين';

  @override
  String get categoryTitleMorning => 'أذكار الصباح';

  @override
  String get categoryTitleEvening => 'أذكار المساء';

  @override
  String get categoryTitleAfterPrayer => 'أذكار بعد الصلاة';

  @override
  String get categoryTitleBeforeSleep => 'أذكار النوم';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navAzkar => 'الأذكار';

  @override
  String get navFavorites => 'المفضلة';

  @override
  String get navSearch => 'بحث';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get navBooks => 'الكتب';

  @override
  String get booksQuranSubtitle => '١١٤ سورة';

  @override
  String get comingSoonLabel => 'قريباً';

  @override
  String get showMoreLabel => 'عرض الحديث والتفاصيل';

  @override
  String get showLessLabel => 'إخفاء التفاصيل';

  @override
  String get hadithLabel => 'الحديث';

  @override
  String get referenceLabel => 'المرجع';

  @override
  String get settingsLanguageHeader => 'اللغة';

  @override
  String hijriDateLabel(int day, String month, int year) {
    return '$day $month $year هـ';
  }

  @override
  String prayerNextLabel(String prayer, String time) {
    return 'التالية: $prayer — $time';
  }

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get locationServiceDisabledMessage =>
      'خدمات الموقع معطّلة. فعّلها لعرض أوقات الصلاة واتجاه القبلة.';

  @override
  String get locationPermissionDeniedMessage =>
      'يلزم إذن الوصول إلى الموقع لعرض أوقات الصلاة واتجاه القبلة.';

  @override
  String get locationGenericErrorMessage => 'تعذّر تحديد موقعك. حاول مرة أخرى.';

  @override
  String get locationTimeoutMessage =>
      'تحديد موقعك يستغرق وقتًا طويلًا. اقترب من نافذة أو أدخل موقعك يدويًا.';

  @override
  String get retryLabel => 'إعادة المحاولة';

  @override
  String get qiblaTitle => 'اتجاه القبلة';

  @override
  String get qiblaEntrySubtitle => 'تحديد اتجاه الكعبة';

  @override
  String qiblaBearingLabel(int degrees) {
    return '$degrees° من الشمال';
  }

  @override
  String get qiblaCompassUnavailable =>
      'لا يحتوي هذا الجهاز على حسّاس بوصلة، لذا لا يتحرك المؤشر. الاتجاه أعلاه محسوب من موقعك.';

  @override
  String get qiblaLocatingMessage => 'جارٍ تحديد موقعك…';

  @override
  String get qiblaWaitingForCompass =>
      'أمسك الهاتف أفقيًا وحرّكه على شكل الرقم ٨ لتنشيط البوصلة.';

  @override
  String get settingsCalculationMethodHeader => 'طريقة حساب أوقات الصلاة';

  @override
  String get settingsAsrMethodHeader => 'حساب العصر';

  @override
  String get asrStandardLabel => 'الجمهور';

  @override
  String get asrStandardDescription => 'الشافعي والمالكي والحنبلي';

  @override
  String get asrHanafiLabel => 'الحنفي';

  @override
  String get asrHanafiDescription => 'العصر متأخر بنحو ساعة';

  @override
  String get settingsThemeHeader => 'المظهر';

  @override
  String get themeSkinStone => 'حجري';

  @override
  String get themeSkinRose => 'وردي';

  @override
  String get themeSkinDark => 'ذهبي داكن';

  @override
  String get enterLocationManuallyButton => 'إدخال الموقع يدويًا';

  @override
  String get manualLocationTitle => 'إدخال الموقع يدويًا';

  @override
  String get manualLocationDescription =>
      'أدخل إحداثياتك لعرض أوقات الصلاة واتجاه القبلة بدون GPS. يمكنك الحصول عليها بالبحث عن مدينتك في خرائط جوجل.';

  @override
  String get manualLocationLatitudeLabel => 'خط العرض';

  @override
  String get manualLocationLongitudeLabel => 'خط الطول';

  @override
  String get manualLocationSaveButton => 'حفظ';

  @override
  String get manualLocationInvalidMessage =>
      'أدخل إحداثيات صالحة (خط العرض من -90 إلى 90، وخط الطول من -180 إلى 180).';

  @override
  String get favoritesEmptyMessage =>
      'لا توجد مفضلات بعد. اضغط على أيقونة القلب في أي ذكر لإضافته هنا.';

  @override
  String get searchHintText => 'ابحث في الأذكار';

  @override
  String get searchPromptMessage => 'اكتب للبحث في جميع الأذكار';

  @override
  String get searchNoResultsMessage => 'لم يتم العثور على أذكار مطابقة';

  @override
  String get navPrayerTimes => 'مواقيت الصلاة';

  @override
  String get navStreak => 'المتابعة';

  @override
  String get categoriesTitle => 'فئات الأذكار';

  @override
  String seeAllLabel(int count) {
    return 'عرض الكل ($count)';
  }

  @override
  String recitedCountLabel(int done, int total) {
    return '$done / $total مقروء';
  }

  @override
  String get nextPrayerEyebrow => 'الصلاة القادمة';

  @override
  String inDurationLabel(int hours, int minutes) {
    return 'بعد $hours س $minutes د';
  }

  @override
  String inMinutesLabel(int minutes) {
    return 'بعد $minutes د';
  }

  @override
  String get openLabel => 'فتح';

  @override
  String get passedLabel => 'انتهت';

  @override
  String get nextLabel => 'القادمة';

  @override
  String get upcomingLabel => 'قادمة';

  @override
  String streakRowLabel(int count) {
    return 'متابعة $count أيام';
  }

  @override
  String get streakKeepGoing => 'واصل التقدم';

  @override
  String get streakCurrentLabel => 'الحالية';

  @override
  String get streakBestLabel => 'الأفضل';

  @override
  String get streakCompletionLabel => 'الإنجاز';

  @override
  String get streakFullLabel => 'مكتمل';

  @override
  String get streakPartialLabel => 'جزئي';

  @override
  String get streakMissedLabel => 'فائت';

  @override
  String get streakDaysLabel => 'يوم';

  @override
  String get settingsAppearanceHeader => 'المظهر';

  @override
  String get appearanceLight => 'نهاري';

  @override
  String get appearanceDark => 'ليلي';

  @override
  String get skyFull => 'سماء حية';

  @override
  String get skyFullDesc =>
      'ألوان الشروق والغروب كاملة، بنفسجي الفجر وأحمر المساء.';

  @override
  String get skyCalm => 'سماء هادئة';

  @override
  String get skyCalmDesc =>
      'نفس الضوء بلا أحمر أو بنفسجي. أزرق فولاذي وذهب باهت.';

  @override
  String get skyWarm => 'سماء ذهبية';

  @override
  String get skyWarmDesc =>
      'شروق وغروب عنبري، عسل عند الظهيرة، وفحم دافئ ليلاً.';

  @override
  String get settingsAccentHeader => 'اللون المميز';

  @override
  String get accentCustomHue => 'درجة مخصصة';

  @override
  String get accentDerivedTokens => 'الألوان المشتقة';

  @override
  String get settingsPrayerSourceHeader => 'مصدر أوقات الصلاة';

  @override
  String get prayerSourceOnline => 'عبر الإنترنت';

  @override
  String get prayerSourceOffline => 'دون اتصال';

  @override
  String get prayerSourceOnlineDescription =>
      'تُجلب من مصدر موثوق عبر الإنترنت، مطابقة للمواقيت الرسمية المنشورة.';

  @override
  String get prayerSourceOfflineDescription =>
      'تُحسب على الجهاز دون اتصال بالإنترنت. قد تختلف بضع دقائق عن المواقيت الرسمية.';

  @override
  String get settingsRemindersHeader => 'التنبيهات';

  @override
  String get reminderMorningAzkar => 'أذكار الصباح';

  @override
  String get reminderEveningAzkar => 'أذكار المساء';

  @override
  String get reminderPrayerTimes => 'مواقيت الصلاة';

  @override
  String get qiblaFinderEyebrow => 'تحديد القبلة';

  @override
  String get qiblaCalibratedLabel => 'معايَر';

  @override
  String get qiblaFacingLabel => 'أنت تواجه القبلة';

  @override
  String qiblaTurnLeftLabel(int degrees) {
    return 'أدر $degrees° يسارًا';
  }

  @override
  String qiblaTurnRightLabel(int degrees) {
    return 'أدر $degrees° يمينًا';
  }

  @override
  String get qiblaHeadingLabel => 'الاتجاه';

  @override
  String get qiblaDistanceLabel => 'إلى مكة';

  @override
  String qiblaDistanceKm(int km) {
    return '$km كم';
  }

  @override
  String get qiblaShortLabel => 'القبلة';

  @override
  String get tasbihTargetLabel => 'الهدف';

  @override
  String get tasbihTapToCount => 'اضغط للعد';

  @override
  String prayerTimesSubtitle(String city, String time) {
    return '$city · $time';
  }

  @override
  String get navQuran => 'القرآن';

  @override
  String get quranTitle => 'القرآن الكريم';

  @override
  String quranVersesLabel(int count) {
    return '$count آية';
  }

  @override
  String get quranMeccan => 'مكية';

  @override
  String get quranMedinan => 'مدنية';

  @override
  String get quranContinueReadingLabel => 'متابعة القراءة';

  @override
  String quranContinueReadingSubtitle(String surah, int verse) {
    return '$surah · الآية $verse';
  }

  @override
  String get quranLoadErrorMessage =>
      'تعذّر تحميل القرآن. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get quranPlayAyahTooltip => 'تشغيل التلاوة';

  @override
  String get quranPauseAyahTooltip => 'إيقاف التلاوة';

  @override
  String get quranBookmarkAyahTooltip => 'إضافة هذه الآية إلى المفضلة';

  @override
  String get tasbihTapAnywhere => 'اضغط في أي مكان';

  @override
  String tasbihRoundLabel(int current, int total) {
    return 'جولة $current من $total';
  }

  @override
  String get tasbihVibrationHint => 'اهتزاز عند كل ضغطة';

  @override
  String get beadDots => 'نقاط';

  @override
  String get beadRings => 'حلقات';

  @override
  String get beadPearls => 'لؤلؤ';

  @override
  String get beadBars => 'شرطات';

  @override
  String get settingsCountdownHeader => 'العد التنازلي';

  @override
  String get countdownFormatCompact => '٢ س ٣٦ د';

  @override
  String get countdownFormatLong => '٢ ساعة ٣٦ دقيقة';

  @override
  String get unitHourShort => 'س';

  @override
  String get unitMinuteShort => 'د';

  @override
  String unitHourLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ساعة',
    );
    return '$_temp0';
  }

  @override
  String unitMinuteLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'دقيقة',
    );
    return '$_temp0';
  }

  @override
  String untilPrayerLabel(String prayer) {
    return 'حتى $prayer';
  }

  @override
  String get nowLabel => 'الآن';

  @override
  String get beginLabel => 'ابدأ';

  @override
  String get tasbihShortLabel => 'التسبيح';

  @override
  String tasbihTodayLabel(int count) {
    return '$count اليوم';
  }

  @override
  String savedCountLabel(int count) {
    return '$count محفوظ';
  }

  @override
  String get previousLabel => 'السابق';

  @override
  String get quranSearchHint => 'ابحث عن سورة…';

  @override
  String get settingsLocationLabel => 'الموقع';

  @override
  String get settingsVersionLabel => 'الإصدار';

  @override
  String get quranTajweedTooltip => 'تلوين التجويد';

  @override
  String get quranTypographyTooltip => 'حجم الخط ونوعه';

  @override
  String get quranTypographyTitle => 'نص القراءة';

  @override
  String get quranFontLabel => 'الخط العربي';

  @override
  String get quranFontSizeLabel => 'حجم الخط';

  @override
  String get quranWordByWordTooltip => 'كلمة بكلمة';

  @override
  String get quranRecitationLoadErrorMessage =>
      'تعذر تحميل هذه التلاوة. تحقق من اتصالك.';

  @override
  String get settingsQuranHeader => 'القرآن';

  @override
  String get settingsReciterLabel => 'القارئ';

  @override
  String get settingsTajweedLabel => 'تلوين التجويد';

  @override
  String get settingsWordByWordLabel => 'الترجمة كلمة بكلمة';

  @override
  String get backgroundSky => 'سماء حية';

  @override
  String get backgroundBlack => 'أسود';

  @override
  String get backgroundMidnight => 'منتصف الليل';

  @override
  String get backgroundSand => 'رملي';

  @override
  String get backgroundOlive => 'زيتوني';

  @override
  String get backgroundPlum => 'برقوقي';

  @override
  String get backgroundRose => 'وردي داكن';

  @override
  String get backgroundBlush => 'وردي فاتح';

  @override
  String get zakatTitle => 'الزكاة';

  @override
  String get zakatEntrySubtitle => 'النصاب والحاسبة';

  @override
  String get zakatNisabHeader => 'حد النصاب';

  @override
  String get zakatGoldNisab => 'نصاب الذهب';

  @override
  String get zakatSilverNisab => 'نصاب الفضة';

  @override
  String zakatNisabDetail(int grams, String price) {
    return '$grams غرام بسعر $price للغرام';
  }

  @override
  String zakatPricesAsOf(String when) {
    return 'أسعار المعادن بتاريخ $when';
  }

  @override
  String get zakatYourWealthHeader => 'أموالك';

  @override
  String get zakatAssetsLabel => 'الأموال الزكوية';

  @override
  String get zakatAssetsHint => 'نقد، ذهب، فضة، أسهم، عروض تجارة';

  @override
  String get zakatLiabilitiesLabel => 'الديون';

  @override
  String get zakatLiabilitiesHint => 'الديون المستحقة الآن';

  @override
  String get zakatDueLabel => 'الزكاة الواجبة (2.5%)';

  @override
  String get zakatNotDueLabel => 'دون النصاب — لا زكاة';

  @override
  String zakatSummary(String net, String nisab) {
    return 'صافي المال $net مقابل نصاب $nisab.';
  }

  @override
  String get zakatDisclaimer =>
      'هذا دليل استرشادي وليس فتوى: النصاب محسوب بأسعار الذهب والفضة الحالية، وقد اختلف العلماء في النصاب المعتبر وفي الأموال التي تُزكّى. اسأل أهل العلم في حالتك.';

  @override
  String get zakatNoPricesMessage =>
      'يعتمد النصاب على أسعار الذهب والفضة الحالية، لذا يلزم الاتصال بالإنترنت مرة واحدة. اتصل وحاول مجددًا — ثم تُحفظ آخر الأسعار للعمل دون اتصال.';

  @override
  String get duasTitle => 'الأدعية';

  @override
  String get duasSubtitle => 'أدعية لكل مناسبة';

  @override
  String get duasSearchHint => 'ابحث في المناسبات…';

  @override
  String get hadithLibraryTitle => 'الحديث';

  @override
  String hadithLibrarySubtitle(int count) {
    return '$count كتب، للقراءة دون اتصال';
  }

  @override
  String hadithCountLabel(int count) {
    return '$count حديث';
  }

  @override
  String get hadithFreeSpaceLabel => 'تحرير مساحة';

  @override
  String hadithFreeSpaceConfirmMessage(String book) {
    return 'تحرير المساحة التي يشغلها $book؟ سيظل متاحًا دون اتصال وسيُحضَّر مرة أخرى عند فتحه.';
  }

  @override
  String get hadithPrepareErrorMessage => 'تعذر فتح هذا الكتاب. حاول مرة أخرى.';

  @override
  String get hadithPreparingMessage => 'جارٍ تحضير الكتاب…';

  @override
  String get hadithSearchHint => 'ابحث في هذا الكتاب…';

  @override
  String get hadithSearchNoResults => 'لا توجد نتائج.';

  @override
  String hadithChaptersLabel(int count) {
    return '$count كتاب';
  }

  @override
  String hadithNumberLabel(String number) {
    return 'حديث $number';
  }

  @override
  String get hadithGradeLabel => 'الدرجة';

  @override
  String get hadithReferenceLabel => 'المرجع';

  @override
  String get hadithExplanationLabel => 'الشرح';

  @override
  String get cancelLabel => 'إلغاء';

  @override
  String get hadithAttribution => 'النص من موقع تحويد (en.tohed.com)';

  @override
  String get quranTajweedLegendTooltip => 'دليل الألوان';

  @override
  String get quranTajweedLegendTitle => 'ألوان التجويد';

  @override
  String get quranTajweedLegendNote =>
      'يلوّن الحكم كل حرف يقع عليه، ومنه الحرف الذي يُخفى فيه النون أو التنوين أو يُدغم فيه، ولذلك قد تبدأ الكلمة التالية باللون نفسه. الألوان مأخوذة من quran.com وأُفتِحت بالقدر الذي يجعلها مقروءة على خلفية داكنة.';

  @override
  String get quranHighlightWordsLabel => 'إبراز الكلمات أثناء التلاوة';

  @override
  String get quranHighlightAccuracyNote =>
      'توقيتات الكلمات مصدرها QUL وليست بالدقة نفسها لكل قارئ. إن اضطرب الإبراز فأوقفه، وستستمر التلاوة آية بآية.';

  @override
  String get quranTranslationLabel => 'الترجمة';

  @override
  String get quranTranslationSearchHint => 'ابحث عن لغة أو مترجم…';

  @override
  String get quranTranslationLoadErrorMessage =>
      'تعذر تحميل قائمة الترجمات. تحقق من الاتصال.';

  @override
  String get quranAyahSearchHint => 'ابحث عن سورة أو آية أو معنى…';

  @override
  String get quranSearchSurahsTab => 'السور';

  @override
  String get quranSearchAyahsTab => 'الآيات';

  @override
  String get quranSearchAyahsEmpty => 'لا توجد نتائج. جرّب كلمات أقل.';

  @override
  String get quranSearchAyahsHint => 'اكتب كلمة من النص العربي أو من الترجمة.';

  @override
  String get hadithChaptersTooltip => 'الأبواب';

  @override
  String get hadithReadAllLabel => 'قراءة الكل';

  @override
  String get hadithChaptersTitle => 'الأبواب';

  @override
  String get duasMachineTranslationNote =>
      'تُرجم آليًا. الأصل هو النص العربي، والإنجليزية ترجمة مرجعية.';

  @override
  String get settingsDisclaimer =>
      'أي تشابه في التصميم أو التسمية أو الميزات مع تطبيقات أو مواقع أخرى هو محض مصادفة؛ فقد صُمِّم هذا التطبيق وبُرمج بالاستعانة بالذكاء الاصطناعي.';

  @override
  String get machineTranslationNote =>
      'تُرجم آليًا. الأصل هو نص الحديث بالعربية.';

  @override
  String get quranPaletteMushaf => 'ألوان المصحف';

  @override
  String get quranPaletteQul => 'ألوان الأحكام';

  @override
  String get azkarDetailsHint => 'الحديث الذي ورد فيه هذا الذكر، ومرجعه.';
}
