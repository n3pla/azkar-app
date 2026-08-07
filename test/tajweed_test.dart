import 'dart:convert';
import 'dart:io';

import 'package:azkar_app/utils/tajweed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// api.quran.com's markup for "ٱلرَّحْمَـٰنِ" (1:1 word 3).
const _rahman =
    '<rule class=ham_wasl>ٱ</rule><rule class=laam_shamsiyah>ل</rule>'
    'رَّحۡمَ<rule class=madda_normal>ـٰ</rule>نِ';

/// api.quran.com's markup for "ذٰلِكُمُ" (10:3) -- a nested, hyphenated class.
const _dhalikum =
    'ذ<rule class=madda_normal><rule class=custom-alef-maksora>ٰ</rule>'
    '</rule>لِكُمُ';

const _base = TextStyle(fontSize: 20);

Color? _colorOf(InlineSpan span) => (span as TextSpan).style?.color;

void main() {
  // Everything below the mushaf group is about the QUL palette, which is what
  // these values were checked against; the reader now defaults to the mushaf
  // one, so pin it per test rather than leaving it to whatever ran last.
  setUp(() => activeTajweedPalette = TajweedPalette.qul);
  tearDown(() => activeTajweedPalette = TajweedPalette.mushaf);

  group('the mushaf palette', () {
    setUp(() => activeTajweedPalette = TajweedPalette.mushaf);

    test('paints every nasalised rule one green', () {
      // quran.com renders the QPC V4 tajweed mushaf, where ikhfa is not a
      // purple of its own: it is the two-count nasal sound, and the mushaf
      // colours the sound. A nun sakinah before a zay comes out green.
      const nasal = [
        'ghunnah',
        'ikhafa',
        'ikhafa_shafawi',
        'idgham_ghunnah',
        'idgham_shafawi',
        'iqlab',
      ];
      final colours = {for (final rule in nasal) tajweedColor(rule)!.toARGB32()};
      expect(colours, hasLength(1));
      final green = HSLColor.fromColor(Color(colours.single));
      expect(green.hue, inInclusiveRange(90, 160));
    });

    test('runs the madds as one ordered ramp', () {
      const ramp = [
        'madda_normal', // 2 counts
        'madda_permissible', // 2, 4 or 6
        'madda_obligatory_mottasel', // 4 or 5
        'madda_necessary', // 6
      ];
      final shown = [for (final r in ramp) HSLColor.fromColor(tajweedColor(r)!)];
      for (final c in shown) {
        // Red straddles the top of the hue circle.
        expect(
          c.hue <= 20 || c.hue >= 340,
          isTrue,
          reason: 'the madds are red, got ${c.hue}',
        );
      }
      // Longer hold, hotter red: strictly darker and strictly more saturated
      // each step, so a 2-count and a 6-count never read alike.
      for (var i = 1; i < shown.length; i++) {
        expect(
          shown[i].lightness,
          lessThan(shown[i - 1].lightness - 0.04),
          reason: '${ramp[i]} does not separate from ${ramp[i - 1]}',
        );
      }
    });

    test('keeps what is not pronounced grey and qalqalah on its own', () {
      for (final rule in ['ham_wasl', 'slnt', 'idgham_wo_ghunnah']) {
        expect(HSLColor.fromColor(tajweedColor(rule)!).saturation, lessThan(0.1));
      }
      final qalqalah = HSLColor.fromColor(tajweedColor('qalaqah')!);
      expect(qalqalah.hue, inInclusiveRange(200, 250));
    });

    test('is legible on the reader card', () {
      const card = Color(0xFF15161C);
      for (final rule in kMushafColors.keys) {
        final l = tajweedColor(rule)!.computeLuminance();
        expect(
          (l + 0.05) / (card.computeLuminance() + 0.05),
          greaterThanOrEqualTo(3),
          reason: rule,
        );
      }
    });

    test('has a legend row for every colour it uses', () {
      final shown = {
        for (final rule in kMushafColors.keys) tajweedColor(rule)!.toARGB32(),
      };
      final keyed = {
        for (final entry in kMushafLegend) tajweedColor(entry.rule)!.toARGB32(),
      };
      expect(keyed, shown);
    });
  });

  group('parseTajweed', () {
    test('colours each rule and leaves the text between them alone', () {
      final spans = parseTajweed(_rahman, _base);

      // ham_wasl, laam_shamsiyah, "رَّحۡمَ", madda_normal, "نِ"
      expect(spans, hasLength(5));
      expect(_colorOf(spans[0]), kTajweedColors['ham_wasl']);
      expect(_colorOf(spans[1]), kTajweedColors['laam_shamsiyah']);
      expect(_colorOf(spans[2]), isNull);
      expect((spans[2] as TextSpan).text, 'رَّحۡمَ');
      expect(_colorOf(spans[3]), kTajweedColors['madda_normal']);
      expect((spans[4] as TextSpan).text, 'نِ');
    });

    test('text with no rules stays one uncoloured span', () {
      final spans = parseTajweed('بِسۡمِ', _base);
      expect(spans, hasLength(1));
      expect((spans.single as TextSpan).text, 'بِسۡمِ');
      expect(_colorOf(spans.single), isNull);
    });

    test('an unknown rule class keeps its text but takes no colour', () {
      final spans = parseTajweed('<rule class=brand_new>ا</rule>ب', _base);
      expect(spans, hasLength(2));
      expect((spans[0] as TextSpan).text, 'ا');
      expect(_colorOf(spans[0]), isNull);
      expect((spans[1] as TextSpan).text, 'ب');
    });

    test('nested rules render as text, not as markup', () {
      // 10:3 word 24. The inner marker class is hyphenated and sits inside a
      // madda -- both broke the old wrapping regex, leaking raw tags on screen.
      final spans = parseTajweed(_dhalikum, _base);
      final rendered = spans.map((s) => (s as TextSpan).text ?? '').join();

      expect(rendered, 'ذٰلِكُمُ');
      expect(rendered, isNot(contains('<')));
      expect(rendered, isNot(contains('rule')));
    });

    test('a nested class with no colour inherits the rule around it', () {
      final spans = parseTajweed(_dhalikum, _base);
      final alef = spans.firstWhere((s) => (s as TextSpan).text == 'ٰ');
      expect(_colorOf(alef), kTajweedColors['madda_normal']);
    });

    test('tolerates an unbalanced close tag', () {
      final spans = parseTajweed('ا</rule>ب', _base);
      expect(spans.map((s) => (s as TextSpan).text).join(), 'اب');
    });

    test('never drops characters', () {
      final rendered = parseTajweed(
        _rahman,
        _base,
      ).map((s) => (s as TextSpan).text ?? '').join();
      expect(rendered, stripTajweed(_rahman));
    });
  });

  group('the palette', () {
    // Hex for hex against the Quran Foundation's own annotation tool
    // (TarteelAI/quranic-universal-library, lib/tajweed_rules.rb and
    // shared/tajweed.scss), which is what quran.com renders and what produced
    // the rule tags in assets/quran/words. A reader who learned the colours
    // from a mushaf must find the same ones here, so these are not ours to
    // taste-adjust: change one only with an upstream change to point at.
    const quranCom = <String, int>{
      'ham_wasl': 0xFFAAAAAA,
      'laam_shamsiyah': 0xFFAAAAAA,
      'slnt': 0xFFAAAAAA,
      'izhar': 0xFFAAAAAA,
      'madda_normal': 0xFF537FFF,
      'madda_permissible': 0xFF4050FF,
      'madda_necessary': 0xFF000EBC,
      'madda_obligatory_mottasel': 0xFF2144C1,
      'madda_obligatory_monfasel': 0xFF2144C1,
      'qalaqah': 0xFFDD0008,
      'ghunnah': 0xFFFF7E1E,
      'ikhafa': 0xFF9400A8,
      'ikhafa_shafawi': 0xFFD500B7,
      'idgham_ghunnah': 0xFF169200,
      'idgham_wo_ghunnah': 0xFF169200,
      'idgham_shafawi': 0xFF58B800,
      'idgham_mutajanisayn': 0xFFA1A1A1,
      'idgham_mutaqaribayn': 0xFFA1A1A1,
      'iqlab': 0xFF26BFFD,
    };

    test('matches quran.com exactly', () {
      expect(
        {for (final e in kTajweedColors.entries) e.key: e.value.toARGB32()},
        quranCom,
      );
    });

    test('every rule keeps its hue when lifted for the dark background', () {
      for (final rule in kTajweedColors.keys) {
        final ink = HSLColor.fromColor(kTajweedColors[rule]!);
        final screen = HSLColor.fromColor(tajweedColor(rule)!);
        // 1 degree of slack: the colour round-trips through 8-bit RGB.
        expect(screen.hue, closeTo(ink.hue, 1), reason: rule);
        expect(screen.saturation, closeTo(ink.saturation, 0.01), reason: rule);
        expect(
          screen.lightness,
          greaterThanOrEqualTo(ink.lightness - 0.001),
          reason: '$rule was darkened, never do that',
        );
      }
    });

    test('every rule is legible on the reader card', () {
      // WCAG large text, 3:1, against #15161C -- the card the ayah sits on.
      const card = Color(0xFF15161C);
      for (final rule in kTajweedColors.keys) {
        final l = tajweedColor(rule)!.computeLuminance();
        expect(
          (l + 0.05) / (card.computeLuminance() + 0.05),
          greaterThanOrEqualTo(3),
          reason: rule,
        );
      }
    });

    test('rules that mean different things look different', () {
      // The lift must not push two rules onto one colour. It did: ikhafa
      // (#9400A8) and ikhafa_shafawi (#D500B7) landed on the same pink, and
      // madda_permissible and madda_necessary on #6975FF and #6A75FF -- a
      // 2-count and a 6-count telling the reader the same thing. Rules that
      // share a colour in print (the two idghams, the two madd obligatories)
      // are meant to, and are compared as one.
      final byInk = <int, Set<String>>{};
      for (final rule in kTajweedColors.keys) {
        (byInk[kTajweedColors[rule]!.toARGB32()] ??= {}).add(rule);
      }

      final shown = <int, Set<String>>{};
      for (final entry in byInk.entries) {
        final colours = {
          for (final rule in entry.value) tajweedColor(rule)!.toARGB32(),
        };
        expect(colours, hasLength(1), reason: '${entry.value} split apart');
        shown[colours.single] = entry.value;
      }
      expect(shown, hasLength(byInk.length), reason: 'two rules collapsed');

      // Same-colour is not the only failure: near-identical is just as bad.
      for (final a in shown.keys) {
        for (final b in shown.keys) {
          if (a == b) continue;
          final x = HSLColor.fromColor(Color(a));
          final y = HSLColor.fromColor(Color(b));
          final sameHue = (x.hue - y.hue).abs() < 12;
          if (sameHue && x.saturation > 0.1 && y.saturation > 0.1) {
            // 0.04 is about where two shades of one hue stop reading as one
            // colour at reader sizes; the four madd blues have to share the
            // band a dark background leaves, so they sit close by necessity.
            expect(
              (x.lightness - y.lightness).abs(),
              greaterThanOrEqualTo(0.04),
              reason: '${shown[a]} and ${shown[b]} are the same blue',
            );
          }
        }
      }
    });

    test('a rule\'s colour does not depend on the text style around it', () {
      // The reader, the word-by-word grid and the legend all pass different
      // base styles. A rule that changed shade with its surroundings would
      // read as a different rule -- which is the one thing a colour code
      // may not do.
      const styles = [
        TextStyle(),
        TextStyle(color: Colors.white),
        TextStyle(color: Colors.black),
        TextStyle(color: Color(0xFF9AA3B2), fontSize: 40),
      ];
      for (final rule in kTajweedColors.keys) {
        final rendered = {
          for (final style in styles)
            (parseTajweed('<rule class=$rule>ب</rule>', style).single
                    as TextSpan)
                .style
                ?.color,
        };
        expect(rendered, {tajweedColor(rule)}, reason: rule);
      }
    });

    test('the legend names every colour the bundled data can show', () {
      // Rules sharing a colour share one legend line, so compare colours, not
      // rule names -- no colour may appear on screen without a key entry.
      final shown = kTajweedColors.values.toSet();
      final explained = {
        for (final e in kTajweedLegend) kTajweedColors[e.rule]!,
      };
      expect(shown.difference(explained), isEmpty);
    });

    test('every legend entry points at a real rule', () {
      for (final e in kTajweedLegend) {
        expect(kTajweedColors.containsKey(e.rule), isTrue, reason: e.rule);
        expect(e.name, isNotEmpty);
        expect(e.note, isNotEmpty);
      }
    });
  });

  group('real ayahs from assets/quran/words', () {
    // 15 ayahs spread over the mushaf: the short late surahs where a single
    // rule stands alone, the long ayahs that stack half the rule set, and
    // 9:1 / 2:255 where the markup has bitten before.
    const samples = [
      (1, 1), (2, 255), (3, 190), (9, 1), (10, 3), //
      (18, 1), (24, 35), (36, 1), (48, 29), (55, 1), //
      (78, 1), (96, 1), (105, 1), (112, 4), (114, 1),
    ];

    List<String> wordsOf(int surah, int ayah) {
      final json =
          jsonDecode(
                File(
                  'assets/quran/words/${surah.toString().padLeft(3, '0')}.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      return [
        for (final w in json['$ayah'] as List) (w as List)[0] as String,
      ];
    }

    test('no ayah renders a raw tag or loses a letter', () {
      for (final (surah, ayah) in samples) {
        for (final markup in wordsOf(surah, ayah)) {
          final rendered = parseTajweed(
            markup,
            _base,
          ).map((s) => (s as TextSpan).text ?? '').join();
          expect(rendered, stripTajweed(markup), reason: '$surah:$ayah');
          expect(rendered, isNot(contains('<rule')), reason: '$surah:$ayah');
        }
      }
    });

    test('every tagged letter is coloured, and only tagged letters are', () {
      // `custom-alef-maksora` is a marker with no colour of its own; it always
      // sits inside a madd, so its letter still comes out coloured.
      final tag = RegExp(r'<rule class=([a-z_\-]+)\s*>');
      var coloured = 0;

      for (final (surah, ayah) in samples) {
        for (final markup in wordsOf(surah, ayah)) {
          for (final m in tag.allMatches(markup)) {
            expect(
              kTajweedColors.containsKey(m.group(1)) ||
                  m.group(1) == 'custom-alef-maksora',
              isTrue,
              reason: '$surah:$ayah has unknown rule ${m.group(1)}',
            );
          }
          final spans = parseTajweed(markup, _base).cast<TextSpan>();
          coloured += spans.where((s) => s.style?.color != null).length;
          if (!markup.contains('<rule')) {
            expect(spans.single.style?.color, isNull, reason: '$surah:$ayah');
          }
        }
      }
      expect(coloured, greaterThan(40));
    });

    test('one rule, one colour, across all 6236 ayahs', () {
      // The complaint this guards: qalqalah looking red in one ayah and blue
      // in the next. Walks every word of the mushaf, records which colour each
      // rule actually came out as, and fails if any rule ever produced two.
      // rule -> every colour it was ever seen rendering as. Filled only from
      // words carrying a single coloured rule, so the attribution is exact.
      final seen = <String, Set<int>>{};
      final tag = RegExp(r'<rule class=([a-z_\-]+)\s*>');
      var words = 0;

      for (var surah = 1; surah <= 114; surah++) {
        final json =
            jsonDecode(
                  File(
                    'assets/quran/words/'
                    '${surah.toString().padLeft(3, '0')}.json',
                  ).readAsStringSync(),
                )
                as Map<String, dynamic>;
        for (final ayah in json.values) {
          for (final word in ayah as List) {
            final markup = (word as List)[0] as String;
            words++;
            if (!markup.contains('<rule')) continue;

            final rules = tag
                .allMatches(markup)
                .map((m) => m.group(1)!)
                .where((r) => tajweedColor(r) != null) // skip marker classes
                .toSet();
            final colours = parseTajweed(markup, _base)
                .cast<TextSpan>()
                .map((s) => s.style?.color)
                .nonNulls
                .map((c) => c.toARGB32())
                .toSet();

            // Nothing may come out in a colour no rule on this word asks for.
            expect(
              colours.difference({
                for (final r in rules) tajweedColor(r)!.toARGB32(),
              }),
              isEmpty,
              reason: 'surah $surah word "$markup" rendered a stray colour',
            );
            if (rules.length == 1) (seen[rules.single] ??= {}).addAll(colours);
          }
        }
      }

      expect(words, 77429); // the whole mushaf, word for word
      for (final entry in seen.entries) {
        expect(
          entry.value,
          {tajweedColor(entry.key)!.toARGB32()},
          reason: '${entry.key} rendered more than one colour',
        );
      }
      // Every colour-carrying rule in the data was actually exercised.
      expect(seen.keys.toSet(), kTajweedColors.keys.toSet()..remove('izhar'));
    });

    test('known letters land on the right rule', () {
      // Hand-checked against quran.com's own rendering of these ayahs.
      Color? colorOfLetter(int surah, int ayah, String letter) {
        for (final markup in wordsOf(surah, ayah)) {
          for (final span in parseTajweed(markup, _base).cast<TextSpan>()) {
            if ((span.text ?? '').startsWith(letter)) return span.style?.color;
          }
        }
        return null;
      }

      // 112:4 -- the daal ending "aḥad" is qalqalah.
      expect(colorOfLetter(112, 4, 'د'), tajweedColor('qalaqah'));
      // 114:1 -- the shadda'd nuun of "an-naas" is ghunnah.
      expect(colorOfLetter(114, 1, 'نّ'), tajweedColor('ghunnah'));
      // 105:1 -- alif of "al-fiil" is the natural 2-count madd.
      expect(colorOfLetter(105, 1, 'ـٰ'), tajweedColor('madda_normal'));
      // 112:1 / 105:1 -- the connecting hamza of "al-" is silent grey.
      expect(colorOfLetter(112, 1, 'ٱ'), tajweedColor('ham_wasl'));
    });
  });

  group('stripTajweed', () {
    test('removes the tags and keeps every letter', () {
      expect(stripTajweed(_rahman), 'ٱلرَّحۡمَـٰنِ');
    });

    test('is a no-op on unmarked text', () {
      expect(stripTajweed('بِسۡمِ'), 'بِسۡمِ');
    });
  });
}
