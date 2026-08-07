import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Accent-derived theme engine — port of the design handoff's `theme.js`.
///
/// The ENTIRE palette is derived from ONE accent color + a dark/light flag.
/// The user never picks a background; they pick an accent, and every other
/// token (bg, surface, text, muted, div, glow, tile) is computed from that
/// accent's hue and saturation. This is why light mode reads as a tinted
/// paper rather than flat grey.
class AppTokens {
  final Color bg;
  final Color surface;
  final Color text;
  final Color muted;
  final Color div;
  final Color acc;
  final Color acc2;
  final Color glow;
  final Color tile;
  final Color onAcc;

  const AppTokens({
    required this.bg,
    required this.surface,
    required this.text,
    required this.muted,
    required this.div,
    required this.acc,
    required this.acc2,
    required this.glow,
    required this.tile,
    required this.onAcc,
  });
}

/// hue in [0, 360), saturation/lightness in [0, 1], alpha in [0, 1].
Color _hsl(double h, double s, double l, [double a = 1]) =>
    HSLColor.fromAHSL(a, h % 360, s.clamp(0, 1), l.clamp(0, 1)).toColor();

/// WCAG relative luminance. Use this — NOT HSL lightness — to decide whether
/// text on a colored fill should be dark or light. HSL lightness mis-polarises
/// saturated greens/yellows/oranges (e.g. #4fd1a5 and #e0b040 both sit at
/// l≈56% yet are visually very different in brightness).
///
/// `relLum(c) > 0.35` → use dark text on that fill.
double relLum(Color c) {
  double lin(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  final r = lin(c.r), g = lin(c.g), b = lin(c.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

/// Builds the 10-token palette from one accent color + a dark/light flag.
AppTokens buildTheme(Color accent, bool dark) {
  final hsl = HSLColor.fromColor(accent);
  final h = hsl.hue;
  final s = hsl.saturation; // 0..1

  if (dark) {
    return AppTokens(
      bg: _hsl(h, math.min(s, 0.24), 0.055),
      surface: _hsl(h, math.min(s, 0.20), 0.10),
      text: _hsl(h, 0.14, 0.96),
      muted: _hsl(h, 0.10, 0.92, 0.55),
      div: _hsl(h, 0.18, 0.88, 0.16),
      acc: accent,
      acc2: _hsl(h, math.min(1, s + 0.08), 0.80),
      glow: _hsl(h, s, 0.60, 0.42),
      tile: _hsl(h, s, 0.62, 0.07),
      onAcc: _hsl(h, 0.40, 0.07),
    );
  }

  return AppTokens(
    bg: _hsl(h, 0.30, 0.97),
    surface: _hsl(h, 0.26, 0.935),
    text: _hsl(h, 0.28, 0.12),
    muted: _hsl(h, 0.16, 0.24, 0.66),
    div: _hsl(h, 0.22, 0.28, 0.2),
    acc: _hsl(h, math.max(0.34, math.min(s, 0.62)), 0.33),
    acc2: _hsl(h, math.min(s, 0.62), 0.44),
    glow: _hsl(h, s, 0.45, 0.2),
    tile: _hsl(h, s, 0.46, 0.07),
    onAcc: _hsl(h, 0.26, 0.98),
  );
}

/// Returns [t] with [accent] swapped in for `acc`/`acc2`/`glow` -- used to
/// re-tint the accent-derived palette with the Badr Lite design's live
/// time-of-day sky accent instead of the manually-picked one.
AppTokens withAccent(AppTokens t, Color accent) => AppTokens(
      bg: t.bg,
      surface: t.surface,
      text: t.text,
      muted: t.muted,
      div: t.div,
      acc: accent,
      acc2: accent,
      glow: accent.withValues(alpha: 0.42),
      tile: t.tile,
      onAcc: t.onAcc,
    );

class AccentPreset {
  final String name;
  final Color color;
  const AccentPreset(this.name, this.color);
}

/// The eight shipped presets, in Settings order.
const List<AccentPreset> accentPresets = [
  AccentPreset('Ice', Color(0xFF7fc4f2)),
  AccentPreset('Jade', Color(0xFF4fd1a5)),
  AccentPreset('Brass', Color(0xFFe0b040)),
  AccentPreset('Violet', Color(0xFFa68bfa)),
  AccentPreset('Clay', Color(0xFFe08a68)),
  AccentPreset('Ember', Color(0xFFf2683f)),
  AccentPreset('Sand', Color(0xFFd8c294)),
  AccentPreset('Mono', Color(0xFFb6c0ca)),
];

/// The default accent when the user hasn't picked one yet.
const Color defaultAccent = Color(0xFF7fc4f2); // Ice

/// Free hue rail → accent. Saturation/lightness are pinned so any hue
/// produces a usable accent.
Color hueToAccent(double degrees) =>
    HSLColor.fromAHSL(1, degrees % 360, 0.74, 0.66).toColor();
