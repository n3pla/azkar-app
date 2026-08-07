import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/file_cache.dart';

/// One timed stretch of an ayah's recitation.
///
/// QUL's tuple is `[wordFrom, wordTo, startMs, endMs]` where `wordFrom` is
/// 0-based-exclusive and `wordTo` is 1-based-inclusive, so a tuple covers the
/// words numbered `wordFrom + 1 .. wordTo` -- a segment can span several words
/// (Sudais reads 1:1 as `[0,1,...]` then `[1,4,...]`, i.e. word 1, then 2-4).
class WordSegment {
  final int firstWord; // 1-based, inclusive
  final int lastWord; // 1-based, inclusive
  final int startMs;
  final int endMs;

  const WordSegment({
    required this.firstWord,
    required this.lastWord,
    required this.startMs,
    required this.endMs,
  });

  bool covers(int wordNumber) =>
      wordNumber >= firstWord && wordNumber <= lastWord;

  /// Some recitations encode the tuple as strings, others as ints.
  static int _int(Object? v) =>
      v is int ? v : int.parse(v.toString().split('.').first);

  factory WordSegment.fromTuple(List<dynamic> t) => WordSegment(
    firstWord: _int(t[0]) + 1,
    lastWord: _int(t[1]),
    startMs: _int(t[2]),
    endMs: _int(t[3]),
  );

  List<int> toJson() => [firstWord - 1, lastWord, startMs, endMs];
}

/// A single ayah's audio file plus its word timings.
class AyahRecitation {
  final String audioUrl;
  final List<WordSegment> segments;

  const AyahRecitation({required this.audioUrl, required this.segments});

  /// The word range being recited at [ms], or null before the first segment.
  ///
  /// A segment is *held* through the silence that follows it rather than
  /// dropped: the timings leave real gaps between words (and a long tail after
  /// the last one, where the reciter is still finishing the word), and
  /// returning null there made the highlight blink off several times an ayah.
  /// Holding the last-started segment tracks what is actually being read.
  ///
  /// Segments are ordered and non-overlapping, so a linear scan is both
  /// correct and cheap at the ~10 segments a typical ayah carries.
  WordSegment? segmentAt(int ms) {
    WordSegment? started;
    for (final s in segments) {
      if (ms < s.startMs) break;
      started = s;
    }
    return started;
  }

  factory AyahRecitation.fromJson(Map<String, dynamic> json) => AyahRecitation(
    audioUrl: json['audio_url'] as String,
    segments: [
      for (final t in (json['segments'] as List? ?? const []))
        if (t is List && t.length >= 4) WordSegment.fromTuple(t),
    ],
  );

  Map<String, dynamic> toJson() => {
    'audio_url': audioUrl,
    'segments': [for (final s in segments) s.toJson()],
  };
}

/// Per-word recitation timings from the Quranic Universal Library.
///
/// `GET /api/v1/audio/ayah_segments/{recitationId}?surah=n&from=k` answers with
/// a *window* of about ten ayahs starting at `k` -- not the whole surah, and
/// not what its own `pagination.next_page` claims (that field reports null even
/// when ayahs remain). So the surah is walked window by window until every
/// ayah is covered.
///
/// The merged result is cached to disk under a key containing the recitation
/// id, which is what makes switching reciter safe: there is no shared cache
/// slot that could go stale.
class QulRecitationService {
  static const _base = 'https://qul.tarteel.ai/api/v1/audio/ayah_segments';

  /// Windows fetched at once. Enough to cover the longest surah in a handful
  /// of rounds without opening dozens of sockets.
  static const _batchSize = 6;

  static String _cacheKey(int recitationId, int surah) =>
      'qul_${recitationId}_$surah';

  /// -> verse key ("2:255") to its audio + segments.
  ///
  /// [verseCount] is how many ayahs the surah has; fetching stops once they
  /// are all covered.
  Future<Map<String, AyahRecitation>> loadSurah(
    int recitationId,
    int surah,
    int verseCount,
  ) async {
    final cached = await FileCache.read(_cacheKey(recitationId, surah));
    if (cached != null) {
      try {
        final parsed = _decode(jsonDecode(cached) as Map<String, dynamic>);
        if (parsed.length >= verseCount) return parsed;
      } catch (_) {
        // fall through and refetch
      }
    }

    final merged = <String, AyahRecitation>{};
    var next = 1;
    var windowSize = 1;

    while (next <= verseCount) {
      // The first call also tells us how big a window is, so the rest can go
      // out in parallel instead of one round trip per ten ayahs.
      final starts = <int>[];
      for (var i = 0; i < (merged.isEmpty ? 1 : _batchSize); i++) {
        final start = next + i * windowSize;
        if (start > verseCount) break;
        starts.add(start);
      }

      final windows = await Future.wait(
        starts.map((s) => _window(recitationId, surah, s)),
      );
      final before = merged.length;
      for (final window in windows) {
        merged.addAll(window);
      }
      if (merged.length == before) break; // no progress: stop rather than spin

      final covered = merged.keys
          .map((k) => int.tryParse(k.split(':')[1]) ?? 0)
          .fold<int>(0, (a, b) => a > b ? a : b);
      if (windows.first.isNotEmpty) {
        windowSize = windows.first.length.clamp(1, verseCount);
      }
      next = covered + 1;
    }

    if (merged.isNotEmpty) {
      await FileCache.write(
        _cacheKey(recitationId, surah),
        jsonEncode({for (final e in merged.entries) e.key: e.value.toJson()}),
      );
    }
    return merged;
  }

  Future<Map<String, AyahRecitation>> _window(
    int recitationId,
    int surah,
    int from,
  ) async {
    final response = await http
        .get(Uri.parse('$_base/$recitationId?surah=$surah&from=$from'))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}');
    }
    return _decode(
      (jsonDecode(response.body) as Map<String, dynamic>)['segments']
              as Map<String, dynamic>? ??
          const {},
    );
  }

  Map<String, AyahRecitation> _decode(Map<String, dynamic> json) => {
    for (final entry in json.entries)
      if (entry.value is Map && (entry.value as Map)['audio_url'] != null)
        entry.key: AyahRecitation.fromJson(
          (entry.value as Map).cast<String, dynamic>(),
        ),
  };
}
