import 'package:azkar_app/models/quran.dart';
import 'package:azkar_app/services/qul_recitation_service.dart';
import 'package:azkar_app/utils/tajweed.dart';
import 'package:azkar_app/widgets/ayah_words.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _accent = Color(0xFF00FF00);

const _words = [
  QuranWord(tajweed: 'بِسۡمِ', transliteration: "bis'mi", translation: 'In'),
  QuranWord(
    tajweed: '<rule class=ham_wasl>ٱ</rule>للَّهِ',
    transliteration: 'l-lahi',
    translation: 'Allah',
  ),
  QuranWord(tajweed: 'نِ', transliteration: 'ni', translation: 'the'),
];

Future<void> _pump(
  WidgetTester tester, {
  List<QuranWord> words = _words,
  WordSegment? highlight,
  bool tajweed = false,
  bool showGloss = false,
  String fallbackText = 'fallback text',
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: AyahWords(
        words: words,
        fallbackText: fallbackText,
        highlight: highlight,
        tajweed: tajweed,
        showGloss: showGloss,
        accent: _accent,
        mutedColor: const Color(0xFF888888),
      ),
    ),
  ),
);

/// Every span in the tree, flattened.
List<TextSpan> _spans(WidgetTester tester) {
  final collected = <TextSpan>[];
  for (final text in tester.widgetList<Text>(find.byType(Text))) {
    final span = text.textSpan;
    if (span == null) continue;
    void walk(InlineSpan s) {
      if (s is TextSpan) {
        collected.add(s);
        for (final child in s.children ?? const <InlineSpan>[]) {
          walk(child);
        }
      }
    }

    walk(span);
  }
  return collected;
}

int _highlightedCount(WidgetTester tester) => _spans(
  tester,
).where((s) => s.style?.backgroundColor != null).length;

void main() {
  testWidgets('highlights exactly the segment word', (tester) async {
    await _pump(
      tester,
      highlight: const WordSegment(
        firstWord: 2,
        lastWord: 2,
        startMs: 0,
        endMs: 1,
      ),
    );
    expect(_highlightedCount(tester), 1);
  });

  testWidgets('highlights every word of a multi-word segment', (tester) async {
    await _pump(
      tester,
      highlight: const WordSegment(
        firstWord: 2,
        lastWord: 3,
        startMs: 0,
        endMs: 1,
      ),
    );
    expect(_highlightedCount(tester), 2);
  });

  testWidgets('highlights nothing when no segment is playing', (tester) async {
    await _pump(tester);
    expect(_highlightedCount(tester), 0);
  });

  testWidgets('renders plain Arabic with tajweed off', (tester) async {
    await _pump(tester);
    final rendered = _spans(tester).map((s) => s.text ?? '').join();
    // The <rule> markup must not reach the screen.
    expect(rendered, isNot(contains('<rule')));
    expect(rendered, contains(stripTajweed(_words[1].tajweed)));
  });

  testWidgets('colours rules with tajweed on', (tester) async {
    await _pump(tester, tajweed: true);
    final colored = _spans(
      tester,
    ).where((s) => s.style?.color == kTajweedColors['ham_wasl']);
    expect(colored, hasLength(1));
  });

  testWidgets('word-by-word shows transliteration and meaning', (tester) async {
    await _pump(tester, showGloss: true);
    expect(find.text("bis'mi"), findsOneWidget);
    expect(find.text('Allah'), findsOneWidget);
  });

  testWidgets('falls back to the ayah text when words are missing', (
    tester,
  ) async {
    await _pump(tester, words: const [], fallbackText: 'the whole ayah');
    expect(find.text('the whole ayah'), findsOneWidget);
  });
}
