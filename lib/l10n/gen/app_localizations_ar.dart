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
}
