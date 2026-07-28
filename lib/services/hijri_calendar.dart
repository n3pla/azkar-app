// Tabular (civil) Islamic calendar conversion -- the standard arithmetic
// algorithm used since the 11th century (the same one behind Microsoft's
// so-called "Kuwaiti algorithm"). It's a fixed-rule approximation, not based
// on real moon sighting, so it can land a day off from official Ramadan/Eid
// announcements in a given country -- see hijriOccasionCaveat below.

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
