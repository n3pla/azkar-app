import 'dart:convert';

import 'package:adhan_dart/adhan_dart.dart';
import 'package:http/http.dart' as http;

/// Where prayer times are sourced from. Defaults to online: an authentic
/// published schedule is preferred over a local astronomical approximation
/// whenever the network is available (see [PrayerTimeService.calculateAsync]).
enum PrayerSource { online, offline }

enum PrayerCalculationMethod {
  muslimWorldLeague,
  egyptian,
  karachi,
  ummAlQura,
  dubai,
  qatar,
  kuwait,
  moonsightingCommittee,
  singapore,
  turkiye,
  tehran,
  northAmerica,
  morocco,
  // Fajr 16 / Isha 15, matching the "Spiritual Administration of Muslims of
  // Russia" method documented by aladhan.com's calculation-methods API --
  // the closest available match for Kazakhstan's DUM-published times, per
  // user confirmation it lines up with the Sajda app's Kazakhstan times far
  // better than any adhan_dart built-in preset does.
  russiaAndKazakhstan,
}

CalculationParameters _paramsFor(PrayerCalculationMethod method) {
  switch (method) {
    case PrayerCalculationMethod.muslimWorldLeague:
      return CalculationMethodParameters.muslimWorldLeague();
    case PrayerCalculationMethod.egyptian:
      return CalculationMethodParameters.egyptian();
    case PrayerCalculationMethod.karachi:
      return CalculationMethodParameters.karachi();
    case PrayerCalculationMethod.ummAlQura:
      return CalculationMethodParameters.ummAlQura();
    case PrayerCalculationMethod.dubai:
      return CalculationMethodParameters.dubai();
    case PrayerCalculationMethod.qatar:
      return CalculationMethodParameters.qatar();
    case PrayerCalculationMethod.kuwait:
      return CalculationMethodParameters.kuwait();
    case PrayerCalculationMethod.moonsightingCommittee:
      return CalculationMethodParameters.moonsightingCommittee();
    case PrayerCalculationMethod.singapore:
      return CalculationMethodParameters.singapore();
    case PrayerCalculationMethod.turkiye:
      return CalculationMethodParameters.turkiye();
    case PrayerCalculationMethod.tehran:
      return CalculationMethodParameters.tehran();
    case PrayerCalculationMethod.northAmerica:
      return CalculationMethodParameters.northAmerica();
    case PrayerCalculationMethod.morocco:
      return CalculationMethodParameters.morocco();
    case PrayerCalculationMethod.russiaAndKazakhstan:
      return CalculationParameters(
        method: CalculationMethod.other,
        fajrAngle: 16,
        ishaAngle: 15,
      )..highLatitudeRule = HighLatitudeRule.twilightAngle;
  }
}

class DailyPrayerTimes {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  const DailyPrayerTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  /// Prayer name/time pairs in the order they occur through the day.
  /// "sunrise" is included since it marks the end of the Fajr window, even
  /// though it isn't a prayer itself.
  List<MapEntry<String, DateTime>> get ordered => [
    MapEntry('fajr', fajr),
    MapEntry('sunrise', sunrise),
    MapEntry('dhuhr', dhuhr),
    MapEntry('asr', asr),
    MapEntry('maghrib', maghrib),
    MapEntry('isha', isha),
  ];

  /// The next prayer strictly after [now], or null if all of today's prayers
  /// (including Isha) have already passed -- callers should fall back to
  /// tomorrow's Fajr in that case.
  MapEntry<String, DateTime>? nextAfter(DateTime now) {
    for (final entry in ordered) {
      if (entry.value.isAfter(now)) return entry;
    }
    return null;
  }
}

class PrayerTimeService {
  DailyPrayerTimes calculate({
    required double latitude,
    required double longitude,
    required DateTime date,
    required PrayerCalculationMethod method,
  }) {
    final coordinates = Coordinates(latitude, longitude);
    final params = _paramsFor(method);
    // The package's own default (middleOfTheNight for every latitude) isn't
    // sufficient above ~48N/S -- e.g. it puts Astana, Kazakhstan (51.2N)
    // Fajr about 50 minutes earlier than mosque-published times in summer.
    // `recommended` switches to seventhOfTheNight past that threshold, per
    // the library's own documented guidance. Skip this for the
    // russiaAndKazakhstan preset, which already picked the high-latitude
    // rule that best matches its own convention (see _paramsFor above).
    if (method != PrayerCalculationMethod.russiaAndKazakhstan) {
      params.highLatitudeRule = HighLatitudeRule.recommended(coordinates);
    }
    final times = PrayerTimes(
      coordinates: coordinates,
      date: date,
      calculationParameters: params,
      precision: true,
    );
    return DailyPrayerTimes(
      fajr: times.fajr.toLocal(),
      sunrise: times.sunrise.toLocal(),
      dhuhr: times.dhuhr.toLocal(),
      asr: times.asr.toLocal(),
      maghrib: times.maghrib.toLocal(),
      isha: times.isha.toLocal(),
    );
  }

  // AlAdhan's numeric calculation-method codes (api.aladhan.com). Methods
  // with no direct AlAdhan equivalent (Morocco) map to null, which skips the
  // online fetch and goes straight to the local calculation.
  static const _aladhanMethodCodes = {
    PrayerCalculationMethod.muslimWorldLeague: 3,
    PrayerCalculationMethod.egyptian: 5,
    PrayerCalculationMethod.karachi: 1,
    PrayerCalculationMethod.ummAlQura: 4,
    PrayerCalculationMethod.dubai: 16,
    PrayerCalculationMethod.qatar: 10,
    PrayerCalculationMethod.kuwait: 9,
    PrayerCalculationMethod.moonsightingCommittee: 15,
    PrayerCalculationMethod.singapore: 11,
    PrayerCalculationMethod.turkiye: 13,
    PrayerCalculationMethod.tehran: 7,
    PrayerCalculationMethod.northAmerica: 2,
    PrayerCalculationMethod.russiaAndKazakhstan: 14,
  };

  /// Prefers an authentic published schedule (the AlAdhan API) over the
  /// local astronomical approximation when [source] is online, silently
  /// falling back to [calculate] if there's no network, the request times
  /// out, the response doesn't parse, or the method has no AlAdhan
  /// equivalent -- the user is never left without prayer times.
  Future<DailyPrayerTimes> calculateAsync({
    required double latitude,
    required double longitude,
    required DateTime date,
    required PrayerCalculationMethod method,
    required PrayerSource source,
  }) async {
    if (source == PrayerSource.online) {
      final aladhanMethod = _aladhanMethodCodes[method];
      if (aladhanMethod != null) {
        try {
          final online = await _fetchOnline(
            latitude: latitude,
            longitude: longitude,
            date: date,
            aladhanMethod: aladhanMethod,
          ).timeout(const Duration(seconds: 8));
          if (online != null) return online;
        } catch (_) {
          // Fall through to the local calculation below.
        }
      }
    }
    return calculate(
      latitude: latitude,
      longitude: longitude,
      date: date,
      method: method,
    );
  }

  Future<DailyPrayerTimes?> _fetchOnline({
    required double latitude,
    required double longitude,
    required DateTime date,
    required int aladhanMethod,
  }) async {
    final dateStamp =
        '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
    final uri = Uri.https('api.aladhan.com', '/v1/timings/$dateStamp', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'method': '$aladhanMethod',
    });
    final response = await http.get(uri);
    if (response.statusCode != 200) return null;
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final timings = body['data']?['timings'] as Map<String, dynamic>?;
    if (timings == null) return null;

    DateTime parseTime(String key) {
      final raw = (timings[key] as String).split(' ').first; // strip "(TZ)"
      final parts = raw.split(':');
      return DateTime(
        date.year,
        date.month,
        date.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
    }

    return DailyPrayerTimes(
      fajr: parseTime('Fajr'),
      sunrise: parseTime('Sunrise'),
      dhuhr: parseTime('Dhuhr'),
      asr: parseTime('Asr'),
      maghrib: parseTime('Maghrib'),
      isha: parseTime('Isha'),
    );
  }
}
