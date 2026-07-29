import '../services/prayer_time_service.dart';

/// Calculation-method organization names are proper nouns, kept as-is
/// regardless of app locale. Shared between Settings and the Prayer Times
/// screen so the two don't drift.
String prayerMethodName(PrayerCalculationMethod method) => switch (method) {
  PrayerCalculationMethod.muslimWorldLeague => 'Muslim World League',
  PrayerCalculationMethod.egyptian => 'Egyptian General Authority',
  PrayerCalculationMethod.karachi => 'University of Islamic Sciences, Karachi',
  PrayerCalculationMethod.ummAlQura => 'Umm al-Qura University, Makkah',
  PrayerCalculationMethod.dubai => 'Dubai',
  PrayerCalculationMethod.qatar => 'Qatar',
  PrayerCalculationMethod.kuwait => 'Kuwait',
  PrayerCalculationMethod.moonsightingCommittee =>
    'Moonsighting Committee Worldwide',
  PrayerCalculationMethod.singapore => 'Singapore',
  PrayerCalculationMethod.turkiye => 'Türkiye (Diyanet)',
  PrayerCalculationMethod.tehran => 'Institute of Geophysics, Tehran',
  PrayerCalculationMethod.northAmerica => 'ISNA (North America)',
  PrayerCalculationMethod.morocco => 'Morocco',
  PrayerCalculationMethod.russiaAndKazakhstan => 'Russia / Kazakhstan (DUM)',
};
