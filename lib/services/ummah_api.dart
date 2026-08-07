import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_keys.dart';
import '../data/file_cache.dart';

/// The Zakat nisab thresholds at a moment in time.
class NisabQuote {
  final String currency;
  final double goldPerGram;
  final double silverPerGram;
  final double goldNisab;
  final double silverNisab;

  /// When the prices were quoted by the provider, and when this app fetched
  /// them. Both are shown, because a cached quote read offline can be days old
  /// and the reader has to be able to tell.
  final DateTime asOf;
  final DateTime fetchedAt;

  const NisabQuote({
    required this.currency,
    required this.goldPerGram,
    required this.silverPerGram,
    required this.goldNisab,
    required this.silverNisab,
    required this.asOf,
    required this.fetchedAt,
  });

  factory NisabQuote.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final gold = data['gold'] as Map<String, dynamic>;
    final silver = data['silver'] as Map<String, dynamic>;
    final prices = data['prices_used'] as Map<String, dynamic>?;
    return NisabQuote(
      currency: data['currency'] as String? ?? 'USD',
      goldPerGram: (gold['price_per_gram'] as num?)?.toDouble() ?? 0,
      silverPerGram: (silver['price_per_gram'] as num?)?.toDouble() ?? 0,
      goldNisab: (gold['monetary_value'] as num?)?.toDouble() ?? 0,
      silverNisab: (silver['monetary_value'] as num?)?.toDouble() ?? 0,
      asOf:
          DateTime.tryParse(prices?['as_of'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
      fetchedAt:
          DateTime.tryParse(json['_fetchedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// ummahapi.com: the app's only network dependency outside Quran text and
/// recitation. Everything it provides degrades to a cached value, and the
/// Hijri date degrades further to local arithmetic -- nothing here is allowed
/// to make an offline app show nothing.
class UmmahApi {
  static const _base = 'https://ummahapi.com/api';
  static const _timeout = Duration(seconds: 10);

  static const _nisabCachePrefix = 'ummah_nisab_';
  static const _hijriOffsetKey = 'ummah_hijri_offset';

  Uri _uri(String path, [Map<String, String> query = const {}]) =>
      Uri.parse('$_base$path').replace(
        queryParameters: {
          ...query,
          // The API works without a key; the key only raises the rate limit.
          if (ApiKeys.ummah.isNotEmpty) 'apikey': ApiKeys.ummah,
        },
      );

  /// Live gold/silver nisab. Returns the cached quote when the network is
  /// unavailable, and null only when there has never been a successful fetch.
  Future<NisabQuote?> nisab(String currency) async {
    final cacheKey = '$_nisabCachePrefix$currency';
    try {
      final response = await http
          .get(_uri('/zakat/nisab', {'currency': currency}))
          .timeout(_timeout);
      if (response.statusCode != 200) {
        throw http.ClientException('HTTP ${response.statusCode}');
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (json['success'] != true) throw const FormatException('not success');
      // Stamped on the way into the cache so a later offline read can say how
      // old the number is.
      json['_fetchedAt'] = DateTime.now().toIso8601String();
      await FileCache.write(cacheKey, jsonEncode(json));
      return NisabQuote.fromJson(json);
    } catch (_) {
      final cached = await FileCache.read(cacheKey);
      if (cached == null) return null;
      try {
        return NisabQuote.fromJson(jsonDecode(cached) as Map<String, dynamic>);
      } catch (_) {
        return null;
      }
    }
  }

  /// The provider's Hijri date for [date], as (year, month, day).
  ///
  /// Returns null on any failure -- the caller then keeps the app's own
  /// tabular calculation, which is what renders the date either way.
  Future<(int, int, int)?> hijriFor(DateTime date) async {
    try {
      final response = await http
          .get(
            _uri('/moon/hijri', {
              'year': '${date.year}',
              'month': '${date.month}',
              'day': '${date.day}',
            }),
          )
          .timeout(_timeout);
      if (response.statusCode != 200) return null;
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>?;
      final hijri = (data?['hijri'] ?? data) as Map<String, dynamic>?;
      final year = (hijri?['year'] as num?)?.toInt();
      final month = (hijri?['month'] as num?)?.toInt();
      final day = (hijri?['day'] as num?)?.toInt();
      if (year == null || month == null || day == null) return null;
      return (year, month, day);
    } catch (_) {
      return null;
    }
  }

  static String get hijriOffsetCacheKey => _hijriOffsetKey;
}
