import 'dart:convert';
import 'dart:io';

import 'package:azkar_app/controllers/quran_settings_controller.dart';
import 'package:azkar_app/utils/tajweed.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the assets produced by tool/build_quran_words.py and
/// tool/scrape_qul_reciters.py -- if a rebuild goes wrong, word highlighting
/// silently points at the wrong word, which is hard to notice by eye.
void main() {
  group('assets/quran/words', () {
    test('every surah file is present', () {
      for (var n = 1; n <= 114; n++) {
        final file = File(
          'assets/quran/words/${n.toString().padLeft(3, '0')}.json',
        );
        expect(file.existsSync(), isTrue, reason: 'missing surah $n');
      }
    });

    test('Al-Fatihah has 7 ayahs and the expected first word', () {
      final json =
          jsonDecode(File('assets/quran/words/001.json').readAsStringSync())
              as Map<String, dynamic>;

      expect(json.keys.length, 7);
      final firstAyah = json['1'] as List;
      expect(firstAyah, hasLength(4)); // bismi llahi r-rahmani r-rahim
      // [tajweed, transliteration, translation]
      expect((firstAyah[0] as List)[1], "bis'mi");
      expect(stripTajweed((firstAyah[0] as List)[0] as String), 'بِسۡمِ');
      expect((firstAyah[1] as List)[2], '(of) Allah');
    });

    test('At-Tawbah starts at ayah 1 with no bismillah row', () {
      // 9:1 is the alignment case for QUL segment word numbers -- At-Tawbah is
      // the one surah with no bismillah, so an off-by-one shows up here first.
      final json =
          jsonDecode(File('assets/quran/words/009.json').readAsStringSync())
              as Map<String, dynamic>;

      expect(json['1'], isNotNull);
      expect((json['1'] as List).isNotEmpty, isTrue);
      expect(json.keys.length, 129);
    });

    test('word entries are well formed across every surah', () {
      var total = 0;
      for (var n = 1; n <= 114; n++) {
        final json =
            jsonDecode(
                  File(
                    'assets/quran/words/${n.toString().padLeft(3, '0')}.json',
                  ).readAsStringSync(),
                )
                as Map<String, dynamic>;
        for (final entry in json.entries) {
          final words = entry.value as List;
          expect(words, isNotEmpty, reason: '$n:${entry.key} has no words');
          for (final word in words) {
            expect(word, hasLength(3), reason: '$n:${entry.key}');
            expect((word as List)[0], isNotEmpty, reason: '$n:${entry.key}');
            // A tag shape the parser cannot read leaks onto the screen as
            // literal markup rather than failing loudly, so assert it here.
            expect(
              stripTajweed(word[0] as String),
              isNot(contains('<')),
              reason: 'unparsed tajweed markup in $n:${entry.key}',
            );
          }
          total += words.length;
        }
      }
      // Matches the tohed export's word_by_word count exactly.
      expect(total, 77429);
    });
  });

  group('assets/quran/reciters.json', () {
    late List<dynamic> reciters;

    setUpAll(() {
      reciters =
          jsonDecode(File('assets/quran/reciters.json').readAsStringSync())
              as List;
    });

    test('is non-empty and every entry has an id and a name', () {
      expect(reciters, isNotEmpty);
      for (final r in reciters) {
        expect((r as Map)['id'], isA<int>());
        expect(r['name'], isA<String>());
        expect((r['name'] as String).trim(), isNotEmpty);
      }
    });

    test('ids and names are unique', () {
      // data-recitation collides across QUL resource ranges, so a duplicate id
      // here means the scraper's disambiguation regressed.
      final ids = reciters.map((r) => (r as Map)['id']).toSet();
      final names = reciters.map((r) => (r as Map)['name']).toSet();
      expect(ids.length, reciters.length);
      expect(names.length, reciters.length);
    });

    test('the default reciter is one the user can actually be served', () {
      final ids = reciters.map((r) => (r as Map)['id'] as int).toSet();
      expect(ids, contains(kDefaultRecitationId));
    });

    test('no HTML entities survived the scrape', () {
      for (final r in reciters) {
        expect((r as Map)['name'], isNot(contains('&#')));
        expect(r['name'], isNot(contains('&amp;')));
      }
    });
  });
}
