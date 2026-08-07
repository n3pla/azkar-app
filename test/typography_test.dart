import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the type scale's light end.
///
/// The design leans on Inter 200 and 300 -- the hero countdown numeral, the
/// hijri line, the tile subtitles, and four of the five prayer rows. Those
/// weights used to be written in the code and not rendered: fonts arrived
/// through google_fonts at runtime, which only registered the weights the
/// text theme happened to request (400/500), so everything lighter silently
/// matched to Regular and the whole screen came out heavier than the design.
/// Offline, nothing resolved at all and the app fell back to the platform face.
///
/// Bundling the families fixed both. This asserts the declaration rather than
/// the rendering because `flutter test` substitutes its own font for every
/// family, so a widget test cannot tell Light from Regular.
void main() {
  // Normalised: git's autocrlf hands this file back with CRLF endings on
  // Windows, and every pattern below anchors on '\n'.
  final pubspec = File(
    'pubspec.yaml',
  ).readAsStringSync().replaceAll('\r\n', '\n');

  /// The `- asset: ...` / `weight: ...` pairs declared under [family].
  Map<String, int?> declaredFonts(String family) {
    // `$` rather than `\Z`, which Dart's regex flavour reads as a literal Z --
    // that silently swallowed the last family in the list.
    final block = RegExp(
      '- family: $family\\n(.*?)(?=\\n    - family: |\$)',
      dotAll: true,
    ).firstMatch(pubspec);
    expect(block, isNotNull, reason: 'no "$family" family in pubspec.yaml');

    final entries = <String, int?>{};
    final lines = block!.group(1)!.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final asset = RegExp(r'- asset: (\S+)').firstMatch(lines[i]);
      if (asset == null) continue;
      final next = i + 1 < lines.length ? lines[i + 1] : '';
      final weight = RegExp(r'weight: (\d+)').firstMatch(next);
      entries[asset.group(1)!] = weight == null
          ? null
          : int.parse(weight.group(1)!);
    }
    return entries;
  }

  test('Inter is bundled at every weight the design uses', () {
    final fonts = declaredFonts('Inter');

    // 200 for the countdown numeral, 300 for the light end, 400/500 body and
    // labels, 600 for the active prayer row.
    expect(
      fonts.values.whereType<int>().toSet(),
      {200, 300, 400, 500, 600},
      reason: 'declared weights: $fonts',
    );
  });

  test('the design\'s other two families are bundled', () {
    expect(declaredFonts('DM Mono'), isNotEmpty);
    expect(declaredFonts('Noto Naskh Arabic'), isNotEmpty);
  });

  test('every declared font file is actually present', () {
    for (final family in ['Inter', 'DM Mono', 'Noto Naskh Arabic', 'Amiri']) {
      for (final asset in declaredFonts(family).keys) {
        expect(
          File(asset).existsSync(),
          isTrue,
          reason: '$family declares $asset, which does not exist',
        );
      }
    }
  });

  test('fonts are not fetched at runtime', () {
    // google_fonts downloads on first use: offline, the whole app renders in
    // the platform default face. Re-adding it would quietly undo the bundle.
    expect(
      pubspec.contains(RegExp(r'^\s+google_fonts:', multiLine: true)),
      isFalse,
    );
  });
}
