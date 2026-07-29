// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'الأذكار والتسبيح';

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
  String get navFavorites => 'المفضلة';

  @override
  String get navSearch => 'بحث';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get comingSoonLabel => 'قريباً';

  @override
  String get showMoreLabel => 'عرض الحديث والتفاصيل';

  @override
  String get showLessLabel => 'إخفاء التفاصيل';

  @override
  String get hadithLabel => 'الحديث';

  @override
  String get virtueLabel => 'الفضل';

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
      'البوصلة الحية غير متاحة على هذا الجهاز أو المتصفح. إليك الاتجاه المحسوب بناءً على موقعك:';

  @override
  String get qiblaEnableCompassButton => 'تفعيل البوصلة';

  @override
  String get settingsCalculationMethodHeader => 'طريقة حساب أوقات الصلاة';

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
}
