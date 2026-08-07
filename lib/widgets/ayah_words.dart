import 'package:flutter/material.dart';

import '../models/quran.dart';
import '../services/qul_recitation_service.dart';
import '../theme/fonts.dart';
import '../utils/tajweed.dart';

/// Renders one ayah's Arabic, optionally tajweed-coloured, word-by-word, and
/// with the word currently being recited highlighted.
///
/// Always renders from [words] when they are available rather than from the
/// ayah's own text: word numbering in [highlight] indexes into this list, so
/// drawing anything else could highlight the wrong word. [fallbackText] keeps
/// the screen working if the bundled word asset is ever missing.
class AyahWords extends StatelessWidget {
  final List<QuranWord> words;
  final String fallbackText;
  final WordSegment? highlight;
  final bool showGloss;
  final bool tajweed;
  final Color accent;
  final Color mutedColor;

  /// Reader typeface and size, from QuranSettingsController. Defaulted so the
  /// widget stays usable in tests and anywhere the settings aren't handy.
  final String fontFamily;
  final double fontSize;

  const AyahWords({
    super.key,
    required this.words,
    required this.fallbackText,
    required this.accent,
    required this.mutedColor,
    this.highlight,
    this.showGloss = false,
    this.tajweed = false,
    this.fontFamily = kArabicFontFamily,
    this.fontSize = 23,
  });

  TextStyle get _arabicStyle => TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSize,
    // Nastaleeq and the Uthmani mushaf script both stack marks well above and
    // below the baseline; a tight line height clips them.
    height: 1.9,
  );

  bool _isHighlighted(int wordNumber) => highlight?.covers(wordNumber) ?? false;

  List<InlineSpan> _spansFor(QuranWord word, TextStyle style) =>
      tajweed ? parseTajweed(word.tajweed, style) : [
        TextSpan(text: stripTajweed(word.tajweed)),
      ];

  @override
  Widget build(BuildContext context) {
    final text = words.isEmpty
        ? Text(
            fallbackText,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: _arabicStyle,
          )
        : showGloss
        ? _buildGlossed(context)
        : _buildFlowing(context);

    // Breathing room scaled to the type size. Uthmani and Nastaleeq glyphs
    // paint ink outside their layout box -- an initial ba's tail, a fatha
    // riding high over the line -- and the card this sits in clips. At 24px
    // the overhang is a pixel or two and nobody notices; at 50px the first
    // letter of the line loses its edge and a harakat can vanish outright.
    // Reserving a fraction of the font size is what keeps the text whole at
    // every setting.
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: fontSize * 0.14,
        vertical: fontSize * 0.08,
      ),
      child: text,
    );
  }

  /// Continuous Arabic text, one span group per word.
  Widget _buildFlowing(BuildContext context) {
    final base = _arabicStyle.copyWith(
      color: DefaultTextStyle.of(context).style.color,
    );
    final spans = <InlineSpan>[];
    for (var i = 0; i < words.length; i++) {
      if (i > 0) spans.add(const TextSpan(text: ' '));
      spans.add(
        TextSpan(
          style: _isHighlighted(i + 1)
              ? TextStyle(backgroundColor: accent.withValues(alpha: 0.20))
              : null,
          children: _spansFor(words[i], base),
        ),
      );
    }
    return Text.rich(
      TextSpan(style: base, children: spans),
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
    );
  }

  /// Word-by-word: each word over its transliteration and meaning.
  Widget _buildGlossed(BuildContext context) {
    final base = _arabicStyle.copyWith(
      // Glossed words carry two lines of latin text under each one, so the
      // Arabic runs a touch smaller and tighter than in flowing mode.
      fontSize: fontSize * 0.9,
      height: 1.5,
      color: DefaultTextStyle.of(context).style.color,
    );
    return Wrap(
      textDirection: TextDirection.rtl,
      alignment: WrapAlignment.start,
      spacing: 4,
      runSpacing: 10,
      children: [
        for (var i = 0; i < words.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: _isHighlighted(i + 1)
                  ? accent.withValues(alpha: 0.20)
                  : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  TextSpan(style: base, children: _spansFor(words[i], base)),
                  textDirection: TextDirection.rtl,
                ),
                Text(
                  words[i].transliteration,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 10,
                    fontStyle: FontStyle.italic,
                    color: mutedColor,
                  ),
                ),
                Text(
                  words[i].translation,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: mutedColor),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
