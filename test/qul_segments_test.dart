import 'dart:convert';

import 'package:azkar_app/services/qul_recitation_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// A real QUL response for Sudais 1:1, where the tuple values are strings and
/// the second segment spans three words (1 then 2-4).
const _sudaisJson = '''
{"1:1":{"audio_url":"https://audio.qurancdn.com/Sudais/mp3/001001.mp3",
        "segments":[["0","1","380","730"],["1","4","740","3082"]]}}
''';

/// Rifai's 1:1, where the same API returns ints rather than strings and the
/// *first* segment spans two words.
const _rifaiJson = '''
{"1:1":{"audio_url":"https://audio.qurancdn.com/Rifai/mp3/001001.mp3",
        "segments":[[0,2,0,1810],[2,3,1820,2770],[3,4,2780,3710]]}}
''';

AyahRecitation _parse(String json) => AyahRecitation.fromJson(
  (jsonDecode(json) as Map<String, dynamic>)['1:1'] as Map<String, dynamic>,
);

void main() {
  test('parses string-encoded tuples and multi-word segments', () {
    final recitation = _parse(_sudaisJson);

    expect(
      recitation.audioUrl,
      'https://audio.qurancdn.com/Sudais/mp3/001001.mp3',
    );
    expect(recitation.segments, hasLength(2));
    // [0, 1, ...] is word 1 alone; [1, 4, ...] is words 2 through 4.
    expect(recitation.segments[0].firstWord, 1);
    expect(recitation.segments[0].lastWord, 1);
    expect(recitation.segments[1].firstWord, 2);
    expect(recitation.segments[1].lastWord, 4);
  });

  test('parses int-encoded tuples the same way', () {
    final recitation = _parse(_rifaiJson);

    expect(recitation.segments, hasLength(3));
    expect(recitation.segments[0].firstWord, 1);
    expect(recitation.segments[0].lastWord, 2);
    expect(recitation.segments[2].lastWord, 4);
  });

  group('segmentAt', () {
    final recitation = _parse(_sudaisJson);

    test('finds the segment mid-way through it', () {
      expect(recitation.segmentAt(500)?.lastWord, 1);
      expect(recitation.segmentAt(2000)?.lastWord, 4);
    });

    test('includes both boundaries', () {
      expect(recitation.segmentAt(380)?.lastWord, 1);
      expect(recitation.segmentAt(730)?.lastWord, 1);
      expect(recitation.segmentAt(740)?.lastWord, 4);
      expect(recitation.segmentAt(3082)?.lastWord, 4);
    });

    test('is null only before the first segment', () {
      expect(recitation.segmentAt(0), isNull);
      expect(recitation.segmentAt(379), isNull);
    });

    test('holds the last started segment through gaps and the tail', () {
      // The highlight used to blink off here: the reciter is still finishing
      // the word, and the next segment has not begun.
      expect(recitation.segmentAt(735)?.lastWord, 1); // between 730 and 740
      expect(recitation.segmentAt(3083)?.lastWord, 4); // past the last end
      expect(recitation.segmentAt(999999)?.lastWord, 4);
    });
  });

  test('covers() spans every word in a multi-word segment', () {
    final segment = _parse(_sudaisJson).segments[1]; // words 2-4
    expect(segment.covers(1), isFalse);
    expect(segment.covers(2), isTrue);
    expect(segment.covers(3), isTrue);
    expect(segment.covers(4), isTrue);
    expect(segment.covers(5), isFalse);
  });

  test('survives a round trip through the disk cache format', () {
    final original = _parse(_sudaisJson);
    final restored = AyahRecitation.fromJson(
      jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
    );

    expect(restored.audioUrl, original.audioUrl);
    expect(restored.segments.length, original.segments.length);
    for (var i = 0; i < original.segments.length; i++) {
      expect(restored.segments[i].firstWord, original.segments[i].firstWord);
      expect(restored.segments[i].lastWord, original.segments[i].lastWord);
      expect(restored.segments[i].startMs, original.segments[i].startMs);
      expect(restored.segments[i].endMs, original.segments[i].endMs);
    }
  });

  test('skips malformed tuples rather than throwing', () {
    final recitation = AyahRecitation.fromJson({
      'audio_url': 'https://example.test/1.mp3',
      'segments': [
        ['0', '1', '0', '100'],
        ['0', '1'], // too short
      ],
    });
    expect(recitation.segments, hasLength(1));
  });
}
