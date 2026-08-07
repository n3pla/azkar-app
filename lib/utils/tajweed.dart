import 'dart:math';

import 'package:flutter/material.dart';

/// api.quran.com serves tajweed-marked Arabic as inline rule tags, e.g.
///
///     <rule class=ham_wasl>ٱ</rule><rule class=laam_shamsiyah>ل</rule>رَّحۡمَ…
///
/// [parseTajweed] turns that into coloured spans; [stripTajweed] gives the
/// plain Arabic. Both work on the same stored string, so plain and coloured
/// renderings are always glyph-identical (see tool/build_quran_words.py).
/// Matches one tag at a time rather than a whole wrapped run: the upstream
/// data nests tags (a `custom-alef-maksora` rule sits inside a `madda_normal`
/// one), which no single non-greedy wrapping pattern can handle. Class names
/// may also contain hyphens.
final _ruleToken = RegExp(
  r'<rule class=([a-z_\-]+)\s*>|</rule>',
  caseSensitive: false,
);

/// Which colour code the reader is set to.
enum TajweedPalette {
  /// The Madinah mushaf's own colouring, which is what quran.com's Tajweed
  /// script shows: everything nasalised is one green, the madds are a red
  /// ramp, silent letters grey. The default, because it is what a reader who
  /// checks against a printed mushaf or against quran.com will see.
  mushaf,

  /// The QUL / alquran.cloud web palette: one hue per rule family, so ikhfa,
  /// idgham and ghunnah are told apart at a glance. Better for study, further
  /// from print.
  qul,
}

/// The Madinah mushaf's grouping. The nasal rules are one colour there on
/// purpose: they are one *sound*, held for two counts, and the mushaf teaches
/// the sound rather than the name of the rule. The madds are a red ramp that
/// deepens with the count held.
///
/// This is the mapping the app renders by default, and it is why a nūn sākinah
/// before a zāy comes out green rather than purple: quran.com's Tajweed script
/// is the QPC V4 mushaf font, not the QUL stylesheet.
const kMushafColors = <String, Color>{
  // Silent / not pronounced.
  'ham_wasl': Color(0xFFAAAAAA),
  'laam_shamsiyah': Color(0xFFAAAAAA),
  'slnt': Color(0xFFAAAAAA),
  'izhar': Color(0xFFAAAAAA),
  // One grey, not two: the mushaf has a single "you do not say this letter"
  // colour, and a legend row per shade of grey teaches nothing.
  'idgham_mutajanisayn': Color(0xFFAAAAAA),
  'idgham_mutaqaribayn': Color(0xFFAAAAAA),
  // Assimilated with no nasal sound: the letter is not pronounced at all.
  'idgham_wo_ghunnah': Color(0xFFAAAAAA),
  // Everything held on the nose, two counts, one green.
  'ghunnah': Color(0xFF169200),
  'ikhafa': Color(0xFF169200),
  'ikhafa_shafawi': Color(0xFF169200),
  'idgham_ghunnah': Color(0xFF169200),
  'idgham_shafawi': Color(0xFF169200),
  'iqlab': Color(0xFF169200),
  // The madds. In print they are one red darkening with the count; on a dark
  // page that ramp has to run the other way, so the longer the hold the
  // hotter the red. Picked for this background directly rather than lifted
  // from print values -- lifting four dark reds bleached them into one pink.
  'madda_normal': Color(0xFFFFB3B3), // 2 counts
  'madda_permissible': Color(0xFFFF8080), // 2, 4 or 6
  'madda_obligatory_mottasel': Color(0xFFFF4D4D), // 4 or 5
  'madda_obligatory_monfasel': Color(0xFFFF4D4D), // 4 or 5
  'madda_necessary': Color(0xFFF01818), // 6 counts
  // Qalqalah is the one bounce, not a nasal and not a madd.
  'qalaqah': Color(0xFF2E6BE6),
};

/// The QUL / alquran.cloud palette: one hue per rule, hex for hex.
///
/// Source: the Quran Foundation's own annotation tool, Tarteel's
/// quranic-universal-library (`lib/tajweed_rules.rb` and
/// `app/assets/stylesheets/shared/tajweed.scss`), which is where the rule tags
/// this app parses are produced. It in turn follows
/// https://alquran.cloud/tajweed-guide. Note this is *not* what quran.com's
/// reader shows: that renders the QPC V4 tajweed mushaf font, whose colouring
/// is [kMushafColors].
///
/// Rules absent from a palette render in the base colour rather than being
/// dropped, so a new rule class appearing upstream degrades to plain text
/// instead of vanishing (`custom-alef-maksora` is one such marker-only class).
const kTajweedColors = <String, Color>{
  // Silent / not pronounced -- grey.
  'ham_wasl': Color(0xFFAAAAAA), // hamzat al-wasl
  'laam_shamsiyah': Color(0xFFAAAAAA), // assimilated (solar) laam
  'slnt': Color(0xFFAAAAAA), // silent letter
  'izhar': Color(0xFFAAAAAA), // clear pronunciation, no rule applied
  // Madd -- blues, deepening with the number of counts held.
  'madda_normal': Color(0xFF537FFF), // 2 counts
  'madda_permissible': Color(0xFF4050FF), // 2, 4 or 6 counts
  'madda_necessary': Color(0xFF000EBC), // 6 counts
  // Names match the upstream data exactly, including its spelling of
  // "qalaqah" and its split of madda obligatory into mottasel/monfasel.
  'madda_obligatory_mottasel': Color(0xFF2144C1), // 4 or 5 counts
  'madda_obligatory_monfasel': Color(0xFF2144C1), // 4 or 5 counts
  'qalaqah': Color(0xFFDD0008),
  'ghunnah': Color(0xFFFF7E1E),
  'ikhafa': Color(0xFF9400A8),
  'ikhafa_shafawi': Color(0xFFD500B7),
  'idgham_ghunnah': Color(0xFF169200),
  'idgham_wo_ghunnah': Color(0xFF169200),
  'idgham_shafawi': Color(0xFF58B800),
  'idgham_mutajanisayn': Color(0xFFA1A1A1),
  'idgham_mutaqaribayn': Color(0xFFA1A1A1),
  'iqlab': Color(0xFF26BFFD),
};

typedef TajweedLegendEntry = ({
  String rule,
  String arabic,
  String name,
  String note,
});

/// The key for whichever palette is on. Two lists rather than one filtered:
/// the mushaf groups by *sound*, the QUL palette by *rule*, so they do not
/// have the same rows.
List<TajweedLegendEntry> tajweedLegend() =>
    activeTajweedPalette == TajweedPalette.mushaf
    ? kMushafLegend
    : kTajweedLegend;

/// The Madinah mushaf's key: one row per colour, because that is how many
/// distinct colours it has.
const kMushafLegend = <TajweedLegendEntry>[
  (
    rule: 'ghunnah',
    arabic: 'غُنَّة',
    name: 'Nasal sound (ghunnah)',
    note:
        'held two counts: ikhfa, iqlab, idgham with ghunnah, doubled nun or meem',
  ),
  (
    rule: 'madda_normal',
    arabic: 'مَدّ طَبِيعِي',
    name: 'Prolongation, 2 counts',
    note: 'natural madd',
  ),
  (
    rule: 'madda_permissible',
    arabic: 'مَدّ جَائِز',
    name: 'Prolongation, 2, 4 or 6 counts',
    note: 'permissible madd',
  ),
  (
    rule: 'madda_obligatory_mottasel',
    arabic: 'مَدّ وَاجِب',
    name: 'Prolongation, 4 or 5 counts',
    note: 'obligatory madd, joined and separated',
  ),
  (
    rule: 'madda_necessary',
    arabic: 'مَدّ لَازِم',
    name: 'Prolongation, 6 counts',
    note: 'necessary madd',
  ),
  (
    rule: 'qalaqah',
    arabic: 'قَلْقَلَة',
    name: 'Qalqalah',
    note: 'echoing bounce on a resting letter',
  ),
  (
    rule: 'ham_wasl',
    arabic: 'حُرُوف لَا تُنْطَق',
    name: 'Not pronounced',
    note: 'hamzat al-wasl, solar laam, idgham without ghunnah',
  ),
];

/// One legend entry per rule the bundled data actually uses, in teaching
/// order. Rules that share a colour are listed together on purpose -- that is
/// how the printed mushaf groups them.
const kTajweedLegend = <TajweedLegendEntry>[
  (rule: 'ghunnah', arabic: 'غُنَّة', name: 'Ghunnah', note: 'nasal sound, 2 counts'),
  (rule: 'qalaqah', arabic: 'قَلْقَلَة', name: 'Qalqalah', note: 'echoing letter'),
  (rule: 'madda_normal', arabic: 'مَدّ طَبِيعِي', name: 'Natural prolongation', note: '2 counts'),
  (rule: 'madda_permissible', arabic: 'مَدّ جَائِز', name: 'Permissible prolongation', note: '2, 4 or 6 counts'),
  (rule: 'madda_obligatory_mottasel', arabic: 'مَدّ وَاجِب مُتَّصِل', name: 'Obligatory prolongation', note: '4 or 5 counts, joined and separated'),
  (rule: 'madda_necessary', arabic: 'مَدّ لَازِم', name: 'Necessary prolongation', note: '6 counts'),
  (rule: 'ikhafa', arabic: 'إِخْفَاء', name: 'Ikhfa', note: 'hidden nun sakinah / tanween'),
  (rule: 'ikhafa_shafawi', arabic: 'إِخْفَاء شَفَوِي', name: 'Ikhfa shafawi', note: 'hidden meem sakinah'),
  (rule: 'idgham_ghunnah', arabic: 'إِدْغَام بِغُنَّة', name: 'Idgham', note: 'merged, with and without ghunnah'),
  (rule: 'idgham_shafawi', arabic: 'إِدْغَام شَفَوِي', name: 'Idgham shafawi', note: 'merged meem'),
  (rule: 'iqlab', arabic: 'إِقْلَاب', name: 'Iqlab', note: 'nun turns into meem'),
  (rule: 'idgham_mutajanisayn', arabic: 'إِدْغَام مُتَجَانِسَيْن', name: 'Idgham mutajanisayn / mutaqaribayn', note: 'letters of the same or near articulation merge'),
  (rule: 'ham_wasl', arabic: 'هَمْزَة وَصْل', name: 'Silent', note: 'hamzat al-wasl, solar laam, unpronounced letters'),
];

/// The reader's card colour. The lift below is measured against it.
const _readerBackground = Color(0xFF15161C);

/// The printed palette is picked for black ink on white paper; this app draws
/// on a near-black ground (`ThemeMode.dark`, no light theme), where
/// `madda_necessary` (#000EBC) is all but invisible. Each colour is lightened
/// hue-and-saturation-untouched until it clears 4.5:1 against that ground, and
/// then stopped -- lifting every dark colour to one fixed lightness instead
/// collapsed `ikhafa` (#9400A8) and `ikhafa_shafawi` (#D500B7) into the same
/// pink, which is worse than the problem it solved. Colours already readable,
/// like `idgham_shafawi`, come through untouched.
///
/// 3:1, not 4.5:1: the reader runs 23px and up, which is WCAG large text.
/// Holding the smaller-text ratio here bleached the madd blues to near-white,
/// far further from the mushaf than they need to be to read cleanly.
Color _readable(Color c) {
  var hsl = HSLColor.fromColor(c);
  while (_contrast(hsl.toColor(), _readerBackground) < 3 &&
      hsl.lightness < 0.85) {
    hsl = hsl.withLightness((hsl.lightness + 0.02).clamp(0.0, 0.85));
  }
  return hsl.toColor();
}

/// WCAG contrast ratio, the standard 1..21.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

/// One lift per palette, done once. [parseTajweed] runs per word on every
/// frame, so nothing here may be recomputed there.
final _display = {
  // The mushaf values are already chosen for this background, so they are
  // only checked for contrast, not re-spread: spreading collapsed the four
  // reds into one pink, which is exactly the ramp it was meant to protect.
  TajweedPalette.mushaf: _buildDisplayPalette(kMushafColors, spread: false),
  TajweedPalette.qul: _buildDisplayPalette(kTajweedColors),
};

/// Which colour code [tajweedColor] answers with. Set once from the reader's
/// setting; a global rather than a parameter because [parseTajweed] is called
/// from the render path of every word.
TajweedPalette activeTajweedPalette = TajweedPalette.mushaf;

/// The lift alone is not enough for the madd ramp. In print those four are one
/// hue getting darker as the count gets longer (#537FFF → #000EBC); on a dark
/// ground every one of them has to be lightened past the same contrast floor,
/// which landed `madda_permissible` and `madda_necessary` on #6975FF and
/// #6A75FF -- indistinguishable, so a 2-count and a 6-count looked alike.
///
/// So after lifting, colours of the same hue are spread back apart over the
/// lightness the dark ground leaves usable, keeping their print order: the
/// longer the madd, the lighter the blue. Hue and saturation still never move,
/// and no colour is ever darkened below what it needs to stay readable.
Map<String, Color> _buildDisplayPalette(
  Map<String, Color> source, {
  bool spread = true,
}) {
  final lifted = <int, HSLColor>{}; // print colour -> lifted
  for (final c in source.values) {
    lifted[c.toARGB32()] ??= HSLColor.fromColor(_readable(c));
  }

  if (!spread) {
    return {
      for (final e in source.entries)
        e.key: lifted[e.value.toARGB32()]!.toColor(),
    };
  }

  // Chain colours whose hues sit within 20 degrees of each other: wide enough
  // to hold the four blues together (227..235 degrees), narrow enough to leave
  // the greens, greys, orange, red and pinks alone. Fixed-width buckets split
  // the blues down the middle, so walk them in hue order instead.
  final byHue = lifted.keys.toList()
    ..sort((a, b) => lifted[a]!.hue.compareTo(lifted[b]!.hue));
  final families = <List<int>>[];
  for (final print in byHue) {
    final last = families.isEmpty ? null : families.last.last;
    if (last != null && (lifted[print]!.hue - lifted[last]!.hue).abs() <= 20) {
      families.last.add(print);
    } else {
      families.add([print]);
    }
  }

  final out = <int, Color>{};
  for (final family in families) {
    // Darkest in print (the longest madd) last, so it ends up the lightest.
    family.sort(
      (a, b) => HSLColor.fromColor(
        Color(b),
      ).lightness.compareTo(HSLColor.fromColor(Color(a)).lightness),
    );

    // Walk up from wherever the lightest member already sits, keeping every
    // member at or above the lightness it needs to be readable, and stopping
    // at 0.8. Not higher: pushing `madda_necessary` to 0.87 turned it into
    // #BEC3FF, which on this ground is white -- no colour at all. The step
    // shrinks to fit whatever band is left rather than running off the top.
    final start = lifted[family.first]!.lightness;
    final step = family.length == 1
        ? 0.0
        : min(0.07, (0.8 - start) / (family.length - 1));

    var previous = double.negativeInfinity;
    for (final print in family) {
      final c = lifted[print]!;
      final lightness = max(c.lightness, previous + step);
      out[print] = c.withLightness(lightness.clamp(0.0, 0.85)).toColor();
      previous = lightness;
    }
  }

  return {
    for (final e in source.entries) e.key: out[e.value.toARGB32()]!,
  };
}

/// The one colour a rule is ever drawn in, or null if it carries no colour.
///
/// Deliberately takes nothing but the rule name. An earlier version chose
/// between the print colour and the lifted one by sniffing the background out
/// of the surrounding text style, which made the same rule come out two
/// different shades depending on which card it landed in -- the whole point of
/// a colour code is that it never moves.
Color? tajweedColor(String rule) => _display[activeTajweedPalette]![rule];

/// Splits [markup] into spans, colouring the ones wrapped in a known rule.
///
/// Unknown rule classes and untagged text keep [base]'s colour, so the result
/// always reads correctly even if the rule set changes upstream. Nested rules
/// take the innermost *coloured* one, so a marker class with no colour of its
/// own (`custom-alef-maksora`) inherits the madda it sits inside.
List<InlineSpan> parseTajweed(String markup, TextStyle base) {
  final spans = <InlineSpan>[];
  final open = <String>[];
  var cursor = 0;

  void emit(int end) {
    if (end <= cursor) return;
    Color? color;
    for (var i = open.length - 1; i >= 0 && color == null; i--) {
      color = tajweedColor(open[i]);
    }
    spans.add(
      TextSpan(
        text: markup.substring(cursor, end),
        style: color == null ? null : base.copyWith(color: color),
      ),
    );
  }

  for (final match in _ruleToken.allMatches(markup)) {
    emit(match.start);
    final opened = match.group(1);
    if (opened != null) {
      open.add(opened.toLowerCase());
    } else if (open.isNotEmpty) {
      // Tolerate a stray close tag rather than throwing on bad data.
      open.removeLast();
    }
    cursor = match.end;
  }
  emit(markup.length);
  return spans;
}

/// The same text with the rule tags removed.
String stripTajweed(String markup) => markup.replaceAll(_ruleToken, '');
