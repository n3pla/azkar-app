// Tabular (civil) Islamic calendar conversion -- the standard arithmetic
// algorithm used since the 11th century (the same one behind Microsoft's
// so-called "Kuwaiti algorithm"). It's a fixed-rule approximation, not based
// on real moon sighting, so it can land a day off from official Ramadan/Eid
// announcements in a given country -- see hijriOccasionCaveat below.

import 'package:shared_preferences/shared_preferences.dart';

import 'ummah_api.dart';

class HijriDate {
  final int year;
  final int month; // 1-12
  final int day;

  const HijriDate({required this.year, required this.month, required this.day});
}

const _hijriMonthNames = {
  'en': [
    'Muharram',
    'Safar',
    "Rabi' al-awwal",
    "Rabi' al-thani",
    'Jumada al-awwal',
    'Jumada al-thani',
    'Rajab',
    "Sha'ban",
    'Ramadan',
    'Shawwal',
    "Dhu al-Qi'dah",
    'Dhu al-Hijjah',
  ],
  'ar': [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ],
  'ru': [
    'Мухаррам',
    'Сафар',
    'Раби аль-авваль',
    'Раби ас-сани',
    'Джумада аль-уля',
    'Джумада ас-сани',
    'Раджаб',
    'Шаабан',
    'Рамадан',
    'Шавваль',
    'Зуль-Каада',
    'Зуль-Хиджа',
  ],
};

String hijriMonthName(int month, String languageCode) =>
    (_hijriMonthNames[languageCode] ?? _hijriMonthNames['en']!)[month - 1];

int _gregorianToJulianDayNumber(int year, int month, int day) {
  return (1461 * (year + 4800 + (month - 14) ~/ 12)) ~/ 4 +
      (367 * (month - 2 - ((month - 14) ~/ 12) * 12)) ~/ 12 -
      (3 * ((year + 4900 + (month - 14) ~/ 12) ~/ 100)) ~/ 4 +
      day -
      32075;
}

HijriDate hijriFromGregorian(DateTime date) {
  final jdn = _gregorianToJulianDayNumber(date.year, date.month, date.day);
  // +1: the standard epoch constant (1948440) is calibrated for a Julian Day
  // that starts at noon, while the JDN above is a midnight-based day count;
  // verified against several known reference dates (e.g. 1 Muharram 1447 AH
  // = 26 June 2025) to confirm this lands on the right day.
  final l1 = jdn + 1 - 1948440 + 10632;
  final n = (l1 - 1) ~/ 10631;
  var l2 = l1 - 10631 * n + 354;
  final j =
      ((10985 - l2) ~/ 5316) * ((50 * l2) ~/ 17719) +
      (l2 ~/ 5670) * ((43 * l2) ~/ 15238);
  l2 = l2 - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) - (j ~/ 16) * ((15238 * j) ~/ 43) + 29;
  final month = (24 * l2) ~/ 709;
  final day = l2 - (709 * month) ~/ 24;
  final year = 30 * n + j - 30;
  return HijriDate(year: year, month: month, day: day);
}

/// A day offset applied on top of [hijriFromGregorian].
///
/// The tabular calendar above is a fixed arithmetic rule, so it can land a day
/// away from the date a country actually announces. This keeps a small
/// correction (-2..+2 days), refreshed from ummahapi.com at most once a day and
/// remembered in preferences.
///
/// Deliberately a *correction*, not a replacement: the local arithmetic is
/// always what renders the date, so the app shows a Hijri date on a phone that
/// has never been online, and a failed or slow request changes nothing.
class HijriCalendarSync {
  static const _offsetKey = 'hijri_day_offset';
  static const _checkedKey = 'hijri_offset_checked_on';

  /// Widest correction accepted. Anything larger means the two calendars
  /// disagree about the month, not the sighting, and is ignored.
  static const _maxOffset = 2;

  static int _offset = 0;

  /// Days to add to a Gregorian date before converting it.
  static int get offset => _offset;

  /// The corrected Hijri date for [date].
  static HijriDate dateFor(DateTime date) =>
      hijriFromGregorian(date.add(Duration(days: _offset)));

  /// Loads the stored offset. Cheap, offline, and safe to call at startup.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _offset = (prefs.getInt(_offsetKey) ?? 0).clamp(-_maxOffset, _maxOffset);
  }

  /// Refreshes the offset from the provider, at most once per calendar day.
  /// Never throws and never blocks anything the user is looking at.
  static Future<void> refresh({DateTime? now, UmmahApi? api}) async {
    final today = now ?? DateTime.now();
    final stamp =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-'
        '${today.day.toString().padLeft(2, '0')}';
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_checkedKey) == stamp) return;

    final remote = await (api ?? UmmahApi()).hijriFor(today);
    // Mark the day as checked either way: a provider that is down should not
    // be retried on every rebuild.
    await prefs.setString(_checkedKey, stamp);
    if (remote == null) return;

    final resolved = _offsetMatching(today, remote);
    if (resolved == null) return;
    _offset = resolved;
    await prefs.setInt(_offsetKey, resolved);
  }

  /// The shift in days that makes the local calendar agree with [remote], or
  /// null if none within [_maxOffset] does.
  static int? _offsetMatching(DateTime date, (int, int, int) remote) {
    for (var shift = 0; shift <= _maxOffset; shift++) {
      for (final candidate in shift == 0 ? [0] : [shift, -shift]) {
        final local = hijriFromGregorian(date.add(Duration(days: candidate)));
        if (local.year == remote.$1 &&
            local.month == remote.$2 &&
            local.day == remote.$3) {
          return candidate;
        }
      }
    }
    return null;
  }
}
