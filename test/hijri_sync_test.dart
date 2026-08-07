import 'package:azkar_app/services/hijri_calendar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The Hijri correction has one property that matters: it must never leave the
/// app unable to show a date. Offline, a failed request, a nonsense answer --
/// all of them have to fall back to the local tabular calculation.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('with no stored offset the corrected date is the local one', () async {
    await HijriCalendarSync.load();
    final date = DateTime(2026, 8, 6);
    expect(HijriCalendarSync.offset, 0);
    expect(
      HijriCalendarSync.dateFor(date).day,
      hijriFromGregorian(date).day,
    );
  });

  test('a stored offset shifts the date by that many days', () async {
    SharedPreferences.setMockInitialValues({'hijri_day_offset': 1});
    await HijriCalendarSync.load();

    final date = DateTime(2026, 8, 6);
    final plain = hijriFromGregorian(date);
    final corrected = HijriCalendarSync.dateFor(date);
    expect(HijriCalendarSync.offset, 1);
    expect(corrected.day, plain.day + 1);
  });

  test('an absurd stored offset is clamped, not trusted', () async {
    SharedPreferences.setMockInitialValues({'hijri_day_offset': 40});
    await HijriCalendarSync.load();
    expect(HijriCalendarSync.offset, 2);
  });

  test('the local calendar matches known reference dates', () {
    // 1 Muharram 1447 AH = 26 June 2025, the reference the converter was
    // calibrated against.
    final newYear = hijriFromGregorian(DateTime(2025, 6, 26));
    expect(newYear.year, 1447);
    expect(newYear.month, 1);
    expect(newYear.day, 1);
  });
}
