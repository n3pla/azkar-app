// One-off content script (not part of the app).
//
// Reorders the morning/evening azkar with a fixed seed, so this app's reading
// order is its own rather than the order every other app built on the same
// public dataset shows. The seed makes it deterministic: re-running produces
// the same order, so the order a user learns stays put across app updates, and
// re-running after a content import is safe.
//
// after_prayer.json and before_sleep.json are deliberately NOT shuffled --
// those are short, traditionally-sequenced sets (Ayat al-Kursi, then the
// 33/33/34 tasbih; the sleep duas in their narrated order), where the sequence
// is part of the content.
//
// Dhikr ids are untouched, so favorites and streak progress survive.
//
// Run with: dart run tool/shuffle_azkar.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';

const _seed = 786; // no significance beyond being fixed and memorable

// Explicit per-file seeds rather than something derived from the path:
// String.hashCode is not guaranteed stable across Dart versions, and the whole
// point here is that a re-run reproduces the same order.
const _files = {
  'assets/azkar/morning.json': _seed,
  'assets/azkar/evening.json': _seed + 1,
};

void main() {
  final encoder = const JsonEncoder.withIndent('  ');

  for (final entry in _files.entries) {
    final path = entry.key;
    final file = File(path);
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final items = (json['items'] as List).toList();

    // Different seed per file so morning and evening do not land in identical
    // orders where they share entries.
    items.shuffle(Random(entry.value));
    json['items'] = items;

    file.writeAsStringSync('${encoder.convert(json)}\n');
    stdout.writeln('Shuffled ${items.length} items in $path');
  }
}
