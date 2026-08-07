import 'dart:io';

import 'package:azkar_app/models/quran.dart';
import 'package:azkar_app/widgets/ayah_words.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Renders an ayah at the largest reader size inside the glass card it
/// actually lives in. The card clips (ClipRRect), so anything the line box
/// does not reserve room for is cut off -- which is how harakat above the
/// letters started disappearing as the font got bigger.
Widget _card(double size, String family, {List<QuranWord> words = const [], bool tajweed = false}) => MaterialApp(
  home: Scaffold(
    backgroundColor: const Color(0xFF0B0C10),
    body: Center(
      child: DefaultTextStyle(
        style: const TextStyle(color: Colors.white),
        child: Padding(
        padding: const EdgeInsets.all(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            color: const Color(0xFF15161C),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: AyahWords(
              words: words,
              // Bismillah: fatha, shadda, sukun, small alef -- every mark
              // that sits high or low.
              fallbackText: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
              accent: const Color(0xFF7CC4B4),
              mutedColor: const Color(0x99FFFFFF),
              fontFamily: family,
              fontSize: size,
              tajweed: tajweed,
            ),
          ),
          ),
        ),
      ),
    ),
  ),
);

/// `flutter test` renders every family as a box-glyph fallback unless the
/// real font is loaded, and boxes cannot show a clipped harakat. Load it.
Future<void> _loadFont(String family, String path) async {
  final bytes = File(path).readAsBytesSync();
  await (FontLoader(family)
        ..addFont(Future.value(ByteData.view(bytes.buffer))))
      .load();
}

/// The real thing the reader draws in tajweed mode: coloured rule spans, not
/// one flat string.
const _tajweedWords = [
  QuranWord(
    tajweed: '<rule class=ham_wasl>بِسْمِ</rule>',
    transliteration: "bis'mi",
    translation: 'In the name',
  ),
  QuranWord(
    tajweed: '<rule class=laam_shamsiyah>ٱللَّهِ</rule>',
    transliteration: 'l-lahi',
    translation: 'of Allah',
  ),
  QuranWord(
    tajweed: 'ٱلرَّحْمَٰنِ',
    transliteration: 'l-raḥmāni',
    translation: 'the Most Gracious',
  ),
  QuranWord(
    tajweed: '<rule class=madda_normal>ٱلرَّحِيمِ</rule>',
    transliteration: 'l-raḥīmi',
    translation: 'the Most Merciful',
  ),
];

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFont('Uthmanic Hafs', 'assets/fonts/UthmanicHafs.ttf');
    await _loadFont('Indopak Nastaleeq', 'assets/fonts/IndopakNastaleeq.ttf');
  });

  // The state the report came from: tajweed colours on, biggest size.
  testWidgets('tajweed spans at max size keep their marks', (tester) async {
    tester.view.physicalSize = const Size(390, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _card(52, 'Uthmanic Hafs', words: _tajweedWords, tajweed: true),
    );
    await expectLater(
      find.byType(ClipRRect).first,
      matchesGoldenFile('goldens/arabic_tajweed_52.png'),
    );
  });

  for (final family in ['Uthmanic Hafs', 'Indopak Nastaleeq']) {
    for (final size in [24.0, 52.0]) {
      final slug =
          '${family.split(' ').first.toLowerCase()}_${size.round()}';
      testWidgets('$family at ${size.round()}px keeps its marks', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(390, 500);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_card(size, family));
        await expectLater(
          find.byType(ClipRRect).first,
          matchesGoldenFile('goldens/arabic_$slug.png'),
        );
      });
    }
  }
}
