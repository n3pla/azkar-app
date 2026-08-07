import 'dart:convert';

import 'package:flutter/services.dart';

/// Machine translations of text the source data only carries in one language.
///
/// Two gaps this fills:
///
///   * the Hisnul Muslim duas, whose pack has Arabic and English and nothing
///     else, so a reader using the app in Russian got the duas in English;
///   * the hadith behind each dhikr, which the azkar data carries only in
///     Arabic -- unreadable to a reader who does not read Arabic.
///
/// Built by `tool/translate_duas.py` and `tool/translate_azkar_hadith.py`.
/// Deliberately an overlay: a missing key falls back to whatever the screen
/// would otherwise show, so a partly translated language still works, and the
/// Arabic -- the text that actually matters -- is never touched.
class MachineTranslations {
  static final _cache = <String, Future<Map<String, String>>>{};

  /// The languages a generated file can exist for. Arabic needs no overlay
  /// (it is the source), and English is the duas' own translation.
  static const _supported = {'ru', 'kk', 'tr'};

  /// Dua translations for [languageCode], keyed by the pack's `hadith_number`.
  static Future<Map<String, String>> duas(String languageCode) =>
      _load('assets/hadith/duas_$languageCode.json', languageCode);

  /// The narration behind each dhikr, keyed by dhikr id. Also generated for
  /// English, which the azkar data has no hadith text in at all.
  static Future<Map<String, String>> azkarHadith(String languageCode) =>
      _load(
        'assets/azkar/hadith_$languageCode.json',
        languageCode,
        alsoEnglish: true,
      );

  static Future<Map<String, String>> _load(
    String asset,
    String languageCode, {
    bool alsoEnglish = false,
  }) {
    final supported =
        _supported.contains(languageCode) ||
        (alsoEnglish && languageCode == 'en');
    if (!supported) return Future.value(const {});
    return _cache.putIfAbsent(asset, () async {
      try {
        final raw = await rootBundle.loadString(asset);
        return (jsonDecode(raw) as Map<String, dynamic>).map(
          (key, value) => MapEntry(key, value as String),
        );
      } catch (_) {
        // Not generated for this language in this build.
        return const {};
      }
    });
  }
}
