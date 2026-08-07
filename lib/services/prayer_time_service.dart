import 'dart:convert';
import 'dart:math' as math;

import 'package:adhan_dart/adhan_dart.dart';
import 'package:http/http.dart' as http;

import '../data/kz_cities.dart';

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
  // The Kazakh muftiate's own published schedule (api.muftyat.kz), the source
  // behind namaz.muftyat.kz. Only for locations inside Kazakhstan; anywhere
  // else it degrades to the Fajr 16 / Isha 15 angles in [_paramsFor].
  kazakhstanMuftyat,
}

/// Which shadow-length rule sets Asr. adhan_dart offers exactly two: the
/// standard rule (shadow = object length), shared by the Shafi'i, Maliki and
/// Hanbali schools, and the Hanafi rule (shadow = twice the object length),
/// which puts Asr roughly 40-60 minutes later.
enum AsrMadhab { standard, hanafi }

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
    // Fajr 16 / Isha 15, matching the "Spiritual Administration of Muslims of
    // Russia" angles -- the fallback when muftyat.kz can't be reached or the
    // location is outside Kazakhstan.
    case PrayerCalculationMethod.kazakhstanMuftyat:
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
    AsrMadhab madhab = AsrMadhab.standard,
  }) {
    final coordinates = Coordinates(latitude, longitude);
    final params = _paramsFor(method);
    params.madhab = madhab == AsrMadhab.hanafi ? Madhab.hanafi : Madhab.shafi;
    // The package's own default (middleOfTheNight for every latitude) isn't
    // sufficient above ~48N/S -- e.g. it puts Astana, Kazakhstan (51.2N)
    // Fajr about 50 minutes earlier than mosque-published times in summer.
    // `recommended` switches to seventhOfTheNight past that threshold, per
    // the library's own documented guidance. Skip this for the
    // kazakhstanMuftyat preset, which already picked the high-latitude
    // rule that best matches its own convention (see _paramsFor above).
    if (method != PrayerCalculationMethod.kazakhstanMuftyat) {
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
    AsrMadhab madhab = AsrMadhab.standard,
  }) async {
    if (source == PrayerSource.online) {
      if (method == PrayerCalculationMethod.kazakhstanMuftyat) {
        try {
          final muftyat = await fetchMuftyat(
            latitude: latitude,
            longitude: longitude,
            date: date,
          ).timeout(const Duration(seconds: 8));
          if (muftyat != null) return muftyat;
        } catch (_) {
          // Fall through to the local calculation below.
        }
      }
      final aladhanMethod = _aladhanMethodCodes[method];
      if (aladhanMethod != null) {
        try {
          final online = await _fetchOnline(
            latitude: latitude,
            longitude: longitude,
            date: date,
            aladhanMethod: aladhanMethod,
            madhab: madhab,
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
      madhab: madhab,
    );
  }

  Future<DailyPrayerTimes?> _fetchOnline({
    required double latitude,
    required double longitude,
    required DateTime date,
    required int aladhanMethod,
    required AsrMadhab madhab,
  }) async {
    final dateStamp =
        '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
    final uri = Uri.https('api.aladhan.com', '/v1/timings/$dateStamp', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'method': '$aladhanMethod',
      // AlAdhan calls the Asr rule "school": 0 = standard, 1 = Hanafi. Without
      // it the online path would silently ignore the user's madhab setting.
      'school': madhab == AsrMadhab.hanafi ? '1' : '0',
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

  /// Nearest muftiate city to [latitude]/[longitude], or null when the point
  /// is farther than [maxKm] from every one of them -- i.e. outside
  /// Kazakhstan, where the muftiate publishes nothing.
  static ({String title, String lat, String lng})? nearestKzCity(
    double latitude,
    double longitude, {
    double maxKm = 200,
  }) {
    // ponytail: equirectangular distance, plenty for picking between cities
    // hundreds of km apart. Swap for haversine only if that stops holding.
    double distanceKm(({String title, String lat, String lng}) city) {
      final dLat = double.parse(city.lat) - latitude;
      final dLng =
          (double.parse(city.lng) - longitude) *
          math.cos(latitude * math.pi / 180);
      return 111.32 * math.sqrt(dLat * dLat + dLng * dLng);
    }

    var best = kzCities.first;
    var bestKm = distanceKm(best);
    for (final city in kzCities.skip(1)) {
      final km = distanceKm(city);
      if (km < bestKm) {
        best = city;
        bestKm = km;
      }
    }
    return bestKm <= maxKm ? best : null;
  }

  /// One year of muftiate times per city, keyed "lat,lng,year" -- the API
  /// only serves whole years, so a day lookup shouldn't re-download one.
  static final Map<String, Map<String, DailyPrayerTimes>> _muftyatCache = {};

  /// Parses the muftiate's whole-year payload into a date-keyed map.
  /// Times are Kazakhstan local (UTC+5, country-wide) and are built as local
  /// `DateTime`s, same as the AlAdhan path above.
  static Map<String, DailyPrayerTimes> parseMuftyatYear(String body) {
    final result = (jsonDecode(body) as Map<String, dynamic>)['result'] as List;
    final days = <String, DailyPrayerTimes>{};
    for (final entry in result.cast<Map<String, dynamic>>()) {
      final stamp = entry['Date'] as String;
      final parts = stamp.split('-').map(int.parse).toList();

      DateTime at(String key) {
        final hm = (entry[key] as String).split(':');
        return DateTime(
          parts[0],
          parts[1],
          parts[2],
          int.parse(hm[0]),
          int.parse(hm[1]),
        );
      }

      days[stamp] = DailyPrayerTimes(
        fajr: at('fajr'),
        sunrise: at('sunrise'),
        dhuhr: at('dhuhr'),
        asr: at('asr'),
        maghrib: at('maghrib'),
        isha: at('isha'),
      );
    }
    return days;
  }

  /// The Kazakh muftiate's published times for [date], or null if the point
  /// is outside Kazakhstan or the API doesn't cover that day.
  Future<DailyPrayerTimes?> fetchMuftyat({
    required double latitude,
    required double longitude,
    required DateTime date,
  }) async {
    final city = nearestKzCity(latitude, longitude);
    if (city == null) return null;
    final key = '${city.lat},${city.lng},${date.year}';
    var year = _muftyatCache[key];
    if (year == null) {
      final response = await http.get(
        Uri.https(
          'api.muftyat.kz',
          '/prayer-times/${date.year}/${city.lat}/${city.lng}',
        ),
      );
      if (response.statusCode != 200) return null;
      year = parseMuftyatYear(utf8.decode(response.bodyBytes));
      _muftyatCache[key] = year;
    }
    final stamp =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return year[stamp];
  }
}
