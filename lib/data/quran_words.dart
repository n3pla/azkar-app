import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/quran.dart';

/// Per-word Quran data bundled at `assets/quran/words/NNN.json`, built by
/// `tool/build_quran_words.py`. Bundling rather than fetching is what makes
/// reading (and word-by-word, and tajweed) work offline from a fresh install.
///
/// A word's number -- the one QUL recitation segments refer to -- is its
/// 1-based position in the ayah's list.
class QuranWords {
  static int? _cachedSurah;
  static Map<int, List<QuranWord>>? _cached;

  /// -> ayah number to its words. Empty on a missing/corrupt asset, which
  /// callers render as plain ayah text instead of failing.
  static Future<Map<int, List<QuranWord>>> forSurah(int surah) async {
    if (_cachedSurah == surah && _cached != null) return _cached!;
    try {
      final raw = await rootBundle.loadString(
        'assets/quran/words/${surah.toString().padLeft(3, '0')}.json',
      );
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final words = <int, List<QuranWord>>{
        for (final entry in json.entries)
          int.parse(entry.key): [
            for (final w in entry.value as List)
              QuranWord(
                tajweed: (w as List)[0] as String,
                transliteration: w[1] as String,
                translation: w[2] as String,
              ),
          ],
      };
      // Only one surah is held at a time -- the reader never shows two.
      _cachedSurah = surah;
      _cached = words;
      return words;
    } catch (_) {
      return const {};
    }
  }
}
