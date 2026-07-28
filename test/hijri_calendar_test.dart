import 'package:flutter_test/flutter_test.dart';

import 'package:azkar_app/services/hijri_calendar.dart';

void main() {
  test('hijriFromGregorian matches known reference dates', () {
    final newYear = hijriFromGregorian(DateTime(2025, 6, 26));
    expect(newYear.year, 1447);
    expect(newYear.month, 1);
    expect(newYear.day, 1);

    final dayAfter = hijriFromGregorian(DateTime(2025, 6, 27));
    expect(dayAfter.year, 1447);
    expect(dayAfter.month, 1);
    expect(dayAfter.day, 2);

    final dayBefore = hijriFromGregorian(DateTime(2025, 6, 25));
    expect(dayBefore.year, 1446);
    expect(dayBefore.month, 12);
    expect(dayBefore.day, 29);

    final eidAlFitr = hijriFromGregorian(DateTime(2025, 3, 30));
    expect(eidAlFitr.year, 1446);
    expect(eidAlFitr.month, 10);
    expect(eidAlFitr.day, 1);
  });

  test('hijriMonthName covers all 12 months in every supported language', () {
    for (final lang in ['en', 'ar', 'ru']) {
      for (var month = 1; month <= 12; month++) {
        expect(hijriMonthName(month, lang), isNotEmpty);
      }
    }
  });
}
