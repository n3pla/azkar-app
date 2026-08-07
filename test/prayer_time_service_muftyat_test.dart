import 'package:azkar_app/services/prayer_time_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('picks the nearest muftiate city, and only inside Kazakhstan', () {
    // A point in an Astana suburb -- the API rejects these exact coordinates,
    // so it has to resolve to Astana's published ones.
    expect(
      PrayerTimeService.nearestKzCity(51.16, 71.47)?.title,
      'Астана қаласы',
    );
    expect(
      PrayerTimeService.nearestKzCity(43.25, 76.90)?.title,
      'Алматы қаласы',
    );
    // Moscow: nothing within range, so the caller falls back to local calc.
    expect(PrayerTimeService.nearestKzCity(55.75, 37.61), isNull);
  });

  test('parses a muftiate year payload by date', () {
    final days = PrayerTimeService.parseMuftyatYear('''
{"result":[
{"imsak":"06:46","fajr":"06:36","sunrise":"08:13","dhuhr":"12:23","asr":"14:36","sunset":"16:18","maghrib":"16:23","isha":"18:00","midnight":"00:18","Date":"2026-01-01"},
{"imsak":"06:46","fajr":"06:36","sunrise":"08:13","dhuhr":"12:24","asr":"14:38","sunset":"16:20","maghrib":"16:25","isha":"18:02","midnight":"00:19","Date":"2026-01-03"}]}
''');
    expect(days.length, 2);
    final day = days['2026-01-03']!;
    expect(day.fajr, DateTime(2026, 1, 3, 6, 36));
    expect(day.isha, DateTime(2026, 1, 3, 18, 2));
    expect(day.nextAfter(DateTime(2026, 1, 3, 12, 30))?.key, 'asr');
  });
}
