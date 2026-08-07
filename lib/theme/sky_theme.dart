import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Live time-of-day sky — port of the Badr Lite prototype's `SKY` keyframe
/// table, `mix()`/`getSky()`, `calmify()`/`warmify()` and `sunPos()`.
///
/// Everything here works in the same 0..1 float RGB space as
/// [AppTokens]/`relLum` in `accent_theme.dart` for consistency with the rest
/// of the theme layer, rather than the 0..255 int channels.
enum SkyPalette { full, calm, warm }

class SkyColors {
  final Color zenith;
  final Color upper;
  final Color lower;
  final Color horizon;
  final Color accent;

  const SkyColors({
    required this.zenith,
    required this.upper,
    required this.lower,
    required this.horizon,
    required this.accent,
  });
}

class _Stop {
  final int m;
  final String z, u, l, h, a;
  const _Stop(this.m, this.z, this.u, this.l, this.h, this.a);
}

/// 26 keyframes across the 24h day (minutes since midnight), straight from
/// the prototype's `SKY` array.
const List<_Stop> _sky = [
  _Stop(0, '#000208', '#010410', '#020812', '#030c18', '#3a5888'),
  _Stop(60, '#000208', '#010410', '#020812', '#04091a', '#3a5888'),
  _Stop(123, '#050318', '#0a0628', '#150a3a', '#200e45', '#b49ee8'),
  _Stop(240, '#0a0525', '#150a40', '#280f55', '#380f5a', '#c4a0e8'),
  _Stop(285, '#08062a', '#180a45', '#3a1060', '#5a1868', '#d0a0e0'),
  _Stop(300, '#100b35', '#2a1055', '#681862', '#8a1e6a', '#e0a0d0'),
  _Stop(320, '#0f1845', '#501850', '#c03828', '#e85820', '#f09060'),
  _Stop(335, '#0c2050', '#3a1840', '#d05020', '#f07820', '#f0a060'),
  _Stop(360, '#0e2860', '#5a3020', '#c06818', '#e08828', '#e8b060'),
  _Stop(390, '#102860', '#1a3060', '#8a5830', '#c07838', '#d0c080'),
  _Stop(450, '#0e2a6a', '#1a3a7a', '#3a5a88', '#6a8ab0', '#70c0d0'),
  _Stop(570, '#0a2060', '#183075', '#2a4880', '#5078a8', '#60b0c8'),
  _Stop(741, '#082060', '#163578', '#284885', '#4870a8', '#5fb3a1'),
  _Stop(870, '#0a1e58', '#183070', '#2a4880', '#4a6898', '#70b8a0'),
  _Stop(991, '#0c1e55', '#1a2c68', '#304878', '#587090', '#80c07c'),
  _Stop(1050, '#101e50', '#282a55', '#784020', '#c07020', '#d0b050'),
  _Stop(1090, '#150f30', '#502818', '#c06018', '#e07820', '#e09840'),
  _Stop(1120, '#120a28', '#601830', '#c03818', '#e85010', '#e87040'),
  _Stop(1150, '#100828', '#701430', '#d03010', '#f05010', '#e86050'),
  _Stop(1203, '#0d0620', '#501028', '#b02810', '#d84010', '#e86858'),
  _Stop(1230, '#090518', '#380a28', '#801830', '#b02848', '#d06880'),
  _Stop(1260, '#060410', '#200820', '#501028', '#781838', '#a06898'),
  _Stop(1300, '#040310', '#100618', '#200820', '#300a28', '#7870b0'),
  _Stop(1369, '#020208', '#060412', '#0c0618', '#120820', '#7090c8'),
  _Stop(1420, '#000208', '#010410', '#020812', '#030a14', '#405888'),
  _Stop(1440, '#000208', '#010410', '#020812', '#030c18', '#3a5888'),
];

Color _hex(String h) => Color(int.parse('FF${h.substring(1)}', radix: 16));

Color _mix(String a, String b, double t) {
  final ca = _hex(a), cb = _hex(b);
  return Color.from(
    alpha: 1,
    red: ca.r + (cb.r - ca.r) * t,
    green: ca.g + (cb.g - ca.g) * t,
    blue: ca.b + (cb.b - ca.b) * t,
  );
}

/// Interpolated sky colors for [m] minutes since midnight.
SkyColors getSky(int m) {
  for (var i = 0; i < _sky.length - 1; i++) {
    if (m >= _sky[i].m && m < _sky[i + 1].m) {
      final t = (m - _sky[i].m) / (_sky[i + 1].m - _sky[i].m);
      final a = _sky[i], b = _sky[i + 1];
      return SkyColors(
        zenith: _mix(a.z, b.z, t),
        upper: _mix(a.u, b.u, t),
        lower: _mix(a.l, b.l, t),
        horizon: _mix(a.h, b.h, t),
        accent: _mix(a.a, b.a, t),
      );
    }
  }
  final s = _sky[0];
  return SkyColors(
    zenith: _hex(s.z),
    upper: _hex(s.u),
    lower: _hex(s.l),
    horizon: _hex(s.h),
    accent: _hex(s.a),
  );
}

double _luma(Color c) => c.r * 0.30 + c.g * 0.52 + c.b * 0.18;

/// "calm": the same light, without the reds/purples — steel blue to pale gold.
Color calmify(Color c) {
  final lum = _luma(c);
  final w = math.pow(lum, 1.5).toDouble();
  return Color.from(
    alpha: 1,
    red: (lum * 0.42 + w * 0.34).clamp(0, 1),
    green: (lum * 0.74 + w * 0.20).clamp(0, 1),
    blue: math.min(1, lum * 1.18 + 0.03),
  );
}

/// "warm": no reds or purples either, but the day runs amber — golden
/// sunrises, honey noon, deep warm charcoal at night.
Color warmify(Color c) {
  final lum = _luma(c);
  final w = math.pow(lum, 1.35).toDouble();
  return Color.from(
    alpha: 1,
    red: math.min(1, lum * 0.86 + w * 0.42),
    green: (lum * 0.70 + w * 0.26).clamp(0, 1),
    blue: (lum * 0.46 + w * 0.06 + 0.02).clamp(0, 1),
  );
}

/// Sky colors for [m] minutes since midnight under the chosen [palette].
SkyColors computeSky(int m, SkyPalette palette) {
  final s = getSky(m);
  if (palette == SkyPalette.full) return s;
  final f = palette == SkyPalette.warm ? warmify : calmify;
  return SkyColors(
    zenith: f(s.zenith),
    upper: f(s.upper),
    lower: f(s.lower),
    horizon: f(s.horizon),
    accent: f(s.accent),
  );
}

class SunPosition {
  /// Percent-of-width/height position (0..100) and altitude (0..1).
  final double x, y, alt;
  const SunPosition(this.x, this.y, this.alt);
}

/// The sun's position along the day arc, or null deep into the night.
///
/// The prototype cut the sun off hard at rise=330min/05:30 and set=1230min/20:30,
/// which made the glow pop in and out. We keep its curve but run it [_dusk]
/// minutes past each end, where `alt` goes negative and `y` passes 100 — the
/// glow slides below the bottom edge instead of vanishing.
///
/// ponytail: rise/set are still the prototype's fixed constants, not the day's
/// real astronomical sunrise/sunset. Thread [DailyPrayerTimes] through
/// [ThemeController] if the sky ever needs to match the actual horizon.
SunPosition? sunPos(int m) {
  const rise = 330, set = 1230, dusk = 50;
  if (m < rise - dusk || m > set + dusk) return null;
  final t = (m - rise) / (set - rise);
  final ang = math.pi * t;
  return SunPosition(
    50 + 45 * math.cos(math.pi - ang),
    82 - 68 * math.sin(ang),
    math.sin(ang),
  );
}

/// The sun disk's warm-to-white tint for the "full" (live) palette, by time
/// of day and altitude.
Color _sunRgb(int m, double alt) {
  if (m < 360 || m > 1200) return const Color.from(alpha: 1, red: 1, green: 100 / 255, blue: 30 / 255);
  if (alt < 0.15) return const Color.from(alpha: 1, red: 1, green: 150 / 255, blue: 50 / 255);
  if (alt < 0.35) return const Color.from(alpha: 1, red: 1, green: 210 / 255, blue: 90 / 255);
  return const Color.from(alpha: 1, red: 1, green: 238 / 255, blue: 170 / 255);
}

/// The sun disk's glow tint under the given palette/time/altitude.
Color sunTint(int m, double alt, SkyPalette palette) {
  if (palette == SkyPalette.warm) {
    return alt > 0.5
        ? const Color.from(alpha: 1, red: 1, green: 214 / 255, blue: 142 / 255)
        : const Color.from(alpha: 1, red: 1, green: 182 / 255, blue: 96 / 255);
  }
  final raw = _sunRgb(m, alt);
  return palette == SkyPalette.calm ? calmify(raw) : raw;
}

/// The three-stop gradient at the sun disk's core (brightest center to the
/// tinted rim), by palette.
List<Color> sunCore(SkyPalette palette) {
  switch (palette) {
    case SkyPalette.warm:
      return [_hex('#fff6de'), _hex('#ffe6b0'), _hex('#fff3d4')];
    case SkyPalette.calm:
      return [_hex('#f4f9ff'), _hex('#e8f1fb'), _hex('#fbfdff')];
    case SkyPalette.full:
      return [_hex('#ffffff'), _hex('#fffde8'), _hex('#fffef5')];
  }
}

/// Faint background stars, [x, y] as percent-of-size positions — the
/// prototype's `STARS` table.
const List<List<double>> skyStars = [
  [12, 8], [28, 18], [45, 6], [62, 14], [78, 10], [90, 22], [35, 30], [55, 25],
  [72, 32], [18, 40], [88, 35], [42, 45], [65, 20], [80, 42], [22, 28],
  [50, 38], [10, 50], [95, 15], [38, 55], [70, 48], [25, 15], [85, 28],
];

/// What sits behind the whole app: the live sky, or one flat scheme that
/// never changes.
///
/// Each solid carries its own four gradient stops and its own accent, because
/// the accent in this design is read off the background -- with the sky
/// switched off, something has to supply it.
///
/// Deliberately a fixed set rather than a colour wheel: every card in the app
/// is translucent black over this, and an arbitrary hex behind glass turns
/// text unreadable about half the time.
enum AppBackground {
  /// The time-of-day sky. The default, and the reason the app looks like it
  /// does at 5am and at noon.
  sky(
    Color(0xFF05070E),
    Color(0xFF05070E),
    Color(0xFF05070E),
    Color(0xFF05070E),
    Color(0xFF7FB2D9),
  ),

  /// True black for OLED panels: the pixels are off, not dark.
  black(
    Color(0xFF000000),
    Color(0xFF000000),
    Color(0xFF030304),
    Color(0xFF070708),
    Color(0xFFB9C2CC),
  ),
  midnight(
    Color(0xFF04070F),
    Color(0xFF071122),
    Color(0xFF0B1B33),
    Color(0xFF102542),
    Color(0xFF6E9CD2),
  ),
  sand(
    Color(0xFF120D07),
    Color(0xFF1D150C),
    Color(0xFF2B2012),
    Color(0xFF3A2C19),
    Color(0xFFD9A566),
  ),
  olive(
    Color(0xFF080C07),
    Color(0xFF10170D),
    Color(0xFF1A2415),
    Color(0xFF25321D),
    Color(0xFF9CBE72),
  ),
  plum(
    Color(0xFF0B0610),
    Color(0xFF160B22),
    Color(0xFF231133),
    Color(0xFF2F1743),
    Color(0xFFB58BE0),
  ),

  /// Deep rose: the dark pink.
  rose(
    Color(0xFF11060B),
    Color(0xFF200A15),
    Color(0xFF321021),
    Color(0xFF43152C),
    Color(0xFFE2789F),
  ),

  /// Blush: the light pink. Noticeably lighter than [rose] -- at the values
  /// this started on, the two were the same swatch twice. Still dark enough
  /// for white type on glass; a genuinely light background would need a
  /// second text palette, which the app does not have.
  blush(
    Color(0xFF2A1C24),
    Color(0xFF402A36),
    Color(0xFF5A3B4B),
    Color(0xFF6E4A5C),
    Color(0xFFFFC2D6),
  );

  final Color zenith;
  final Color upper;
  final Color lower;
  final Color horizon;
  final Color accent;

  const AppBackground(
    this.zenith,
    this.upper,
    this.lower,
    this.horizon,
    this.accent,
  );

  SkyColors get colors => SkyColors(
    zenith: zenith,
    upper: upper,
    lower: lower,
    horizon: horizon,
    accent: accent,
  );
}
