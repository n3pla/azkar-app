import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the machine-assisted narration translations against their Arabic
/// source. Not a proof of scholarship -- it is the mechanical half: nothing
/// dropped, nothing invented, the numbers and the names still there.
///
/// The Arabic remains the source of truth in the app; these files only decide
/// what a non-Arabic reader is shown instead of a script they cannot read.
void main() {
  final sources = <String, String>{};
  for (final file in Directory('assets/azkar').listSync().whereType<File>()) {
    if (!file.path.endsWith('.json')) continue;
    if (file.path.contains('hadith_')) continue;
    final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    for (final item in data['items'] as List) {
      final map = item as Map<String, dynamic>;
      final text = (map['hadithText'] as String? ?? '').trim();
      if (text.isNotEmpty) sources[map['id'] as String] = text;
    }
  }

  Map<String, String> load(String language) {
    final file = File('assets/azkar/hadith_$language.json');
    if (!file.existsSync()) return const {};
    return (jsonDecode(file.readAsStringSync()) as Map<String, dynamic>).map(
      (key, value) => MapEntry(key, value as String),
    );
  }

  test('there is a source narration to translate at all', () {
    expect(sources, isNotEmpty);
  });

  for (final language in ['ru', 'en']) {
    group(language, () {
      final translations = load(language);

      test('covers every narration', () {
        expect(
          sources.keys.where((id) => !translations.containsKey(id)),
          isEmpty,
          reason: 'run tool/translate_azkar_hadith.py $language',
        );
      });

      test('has no entry for a narration that does not exist', () {
        expect(translations.keys.where((id) => !sources.containsKey(id)), isEmpty);
      });

      test('carries no Arabic script left untranslated', () {
        final arabic = RegExp('[ء-ي]');
        for (final entry in translations.entries) {
          expect(
            arabic.hasMatch(entry.value),
            isFalse,
            reason: '${entry.key} still contains Arabic letters',
          );
        }
      });

      test('keeps the honorific wherever the source has one', () {
        const salawat = 'صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ';
        const marker = {'ru': 'да благословит его Аллах', 'en': 'peace be upon him'};
        for (final entry in translations.entries) {
          final source = sources[entry.key]!;
          if (!source.contains(salawat)) continue;
          expect(
            entry.value.toLowerCase(),
            contains(marker[language]!.toLowerCase()),
            reason: '${entry.key} drops the honorific',
          );
        }
      });

      test('keeps the counts the narration turns on', () {
        const counts = {
          'ثَلَاثَ': {'ru': ['трижды', 'три'], 'en': ['three', 'thrice']},
          'سَبْعَ': {'ru': ['семь'], 'en': ['seven']},
          'عَشْرَ': {'ru': ['десять', 'десятью'], 'en': ['ten']},
          'مِائَةَ': {'ru': ['сто'], 'en': ['hundred']},
        };
        for (final entry in translations.entries) {
          final source = sources[entry.key]!;
          for (final count in counts.entries) {
            if (!source.contains(count.key)) continue;
            expect(
              count.value[language]!.any(
                (word) => entry.value.toLowerCase().contains(word),
              ),
              isTrue,
              reason: '${entry.key} loses the count "${count.key}"',
            );
          }
        }
      });

      test('is a whole narration, not a summary', () {
        for (final entry in translations.entries) {
          final source = sources[entry.key]!;
          // A translation of a hadith runs longer than the Arabic in words but
          // similar in characters; anything under half is a summary, and
          // anything over four times is padded with commentary.
          final ratio = entry.value.length / source.length;
          expect(
            ratio,
            inInclusiveRange(0.5, 4.0),
            reason: '${entry.key} is ${ratio.toStringAsFixed(2)}x the source',
          );
        }
      });

      test('names the narrator chain where the source has one', () {
        const told = {'ru': 'рассказал', 'en': 'narrated'};
        for (final entry in translations.entries) {
          if (!sources[entry.key]!.contains('حَدَّثَنَا')) continue;
          expect(
            entry.value.toLowerCase(),
            contains(told[language]!),
            reason: '${entry.key} drops the chain of narrators',
          );
        }
      });
    });
  }
}
