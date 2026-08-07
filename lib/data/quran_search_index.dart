import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../utils/search_text.dart';

/// One ayah, reduced to the two strings worth searching.
class AyahSearchHit {
  final int surahNumber;
  final int verseNumber;
  final String arabic;
  final String gloss;

  const AyahSearchHit({
    required this.surahNumber,
    required this.verseNumber,
    required this.arabic,
    required this.gloss,
  });

  String get verseKey => '$surahNumber:$verseNumber';
}

/// Offline search across all 6236 ayahs.
///
/// Backed by `assets/quran/search_index.json` (built by
/// tool/build_quran_search_index.py from the same word data the reader draws),
/// so this works with no connection and does not depend on which translation
/// the reader currently has selected.
///
/// The folded forms are computed once on load and kept, not recomputed per
/// keystroke: folding 6236 ayahs takes long enough to be felt while typing.
class QuranSearchIndex {
  static const _asset = 'assets/quran/search_index.json';

  static Future<List<_Entry>>? _entries;

  /// Loads and folds the index off the UI thread. Cached for the process.
  static Future<void> warmUp() => _load();

  static Future<List<_Entry>> _load() =>
      _entries ??= rootBundle.loadString(_asset).then(
        (raw) => compute(_parse, raw),
      );

  /// Ayahs where every word of [query] appears, in mushaf order.
  ///
  /// Empty for a blank query rather than "everything" -- a search box that
  /// answers nothing with 6236 rows is answering the wrong question.
  static Future<List<AyahSearchHit>> search(String query, {int limit = 60}) async {
    final words = foldSearch(query).split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return const [];
    final entries = await _load();
    final hits = <AyahSearchHit>[];
    for (final entry in entries) {
      if (words.every(entry.folded.contains)) {
        hits.add(entry.hit);
        if (hits.length == limit) break;
      }
    }
    return hits;
  }
}

class _Entry {
  final AyahSearchHit hit;

  /// Folded Arabic and folded gloss in one haystack, so a query mixing the two
  /// still matches.
  final String folded;

  const _Entry(this.hit, this.folded);
}

List<_Entry> _parse(String raw) {
  final json = jsonDecode(raw) as Map<String, dynamic>;
  final out = <_Entry>[];
  for (final entry in json.entries) {
    final key = entry.key.split(':');
    final value = (entry.value as List).cast<String>();
    out.add(
      _Entry(
        AyahSearchHit(
          surahNumber: int.parse(key[0]),
          verseNumber: int.parse(key[1]),
          arabic: value[0],
          gloss: value.length > 1 ? value[1] : '',
        ),
        '${foldSearch(value[0])} ${foldSearch(value.length > 1 ? value[1] : '')}',
      ),
    );
  }
  return out;
}
