import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/prayer_time_service.dart';
import '../theme/fonts.dart';

/// The arc across the 5 daily prayers with a sun marker at the current time
/// of day -- port of the Badr Lite prototype's `arcEl()`. Spans sunrise-ish
/// (Fajr) to Isha, using the day's real, computed prayer times rather than
/// the prototype's hardcoded demo times.
class PrayerSunArc extends StatelessWidget {
  final DailyPrayerTimes times;
  final DateTime now;
  final Color accent;
  final String Function(String key) labelFor;
  final double height;

  const PrayerSunArc({
    super.key,
    required this.times,
    required this.now,
    required this.accent,
    required this.labelFor,
    this.height = 150,
  });

  /// Room below the arc for the FAJR/ISHA labels, which the prototype paints
  /// outside its `overflow: visible` SVG box.
  static const _labelGutter = 26.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height + _labelGutter,
      child: CustomPaint(
        painter: _ArcPainter(
          times: times,
          now: now,
          accent: accent,
          labelFor: labelFor,
          arcHeight: height,
        ),
      ),
    );
  }
}

/// A point on the arc at [t] (0 = Fajr end, 1 = Isha end), in the parametric
/// form of the very same half-ellipse the track stroke draws -- which is why
/// the prayer nodes sit exactly on the line with no offset.
Offset arcPointAt(double cx, double cy, double rx, double ry, double t) {
  final ang = math.pi - t * math.pi;
  return Offset(cx + rx * math.cos(ang), cy - ry * math.sin(ang).abs());
}

class _ArcPainter extends CustomPainter {
  final DailyPrayerTimes times;
  final DateTime now;
  final Color accent;
  final String Function(String key) labelFor;
  final double arcHeight;

  _ArcPainter({
    required this.times,
    required this.now,
    required this.accent,
    required this.labelFor,
    required this.arcHeight,
  });

  static const _prayerKeys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

  double _minutesOf(DateTime t) => t.hour * 60 + t.minute + t.second / 60;

  @override
  void paint(Canvas canvas, Size size) {
    // The arc occupies only the top [arcHeight] of the box; the rest is the
    // label gutter, so FAJR/ISHA can never clip off the bottom.
    final rx = size.width * 0.44;
    final ry = arcHeight * 0.88;
    final cx = size.width / 2;
    final cy = arcHeight + 8;

    final start = _minutesOf(times.fajr);
    final end = _minutesOf(times.isha);
    final m = _minutesOf(now);
    final prog = ((m - start) / (end - start)).clamp(0.0, 1.0);

    Offset pointAt(double t) => arcPointAt(cx, cy, rx, ry, t);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.12);
    final trackPath = Path()
      ..moveTo(cx - rx, cy)
      ..arcToPoint(
        Offset(cx + rx, cy),
        radius: Radius.elliptical(rx, ry),
        clockwise: true,
      );
    canvas.drawPath(trackPath, trackPaint);

    final cp = math.max(0.005, prog);
    final fillPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      // Subtle teal, matching the target's 0x664ECCC6 -- the hue comes from
      // the live sky accent so it still tracks time of day and palette.
      ..color = accent.withValues(alpha: 0.4);
    final fillEnd = pointAt(cp);
    final fillPath = Path()
      ..moveTo(cx - rx, cy)
      ..arcToPoint(fillEnd, radius: Radius.elliptical(rx, ry), clockwise: true);
    canvas.drawPath(fillPath, fillPaint);

    for (final key in _prayerKeys) {
      final entry = times.ordered.firstWhere((e) => e.key == key);
      final t = ((_minutesOf(entry.value) - start) / (end - start)).clamp(
        0.0,
        1.0,
      );
      final passed = prog >= t;
      final p = pointAt(t);
      canvas.drawCircle(
        p,
        passed ? 3.2 : 2.4,
        Paint()..color = passed ? accent : Colors.white.withValues(alpha: 0.24),
      );
    }

    final sunP = pointAt(prog);
    canvas.drawCircle(
      sunP,
      16,
      Paint()..color = accent.withValues(alpha: 0.14),
    );
    canvas.drawCircle(sunP, 6, Paint()..color = accent);
    canvas.drawCircle(sunP, 2.8, Paint()..color = Colors.white);

    _drawLabel(
      canvas,
      labelFor('fajr').toUpperCase(),
      Offset(cx - rx, cy + 16),
    );
    _drawLabel(
      canvas,
      labelFor('isha').toUpperCase(),
      Offset(cx + rx, cy + 16),
    );
  }

  void _drawLabel(Canvas canvas, String text, Offset center) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: kMonoFontFamily,
          fontSize: 9,
          letterSpacing: 1.2,
          color: Colors.white.withValues(alpha: 0.35),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _ArcPainter oldDelegate) =>
      oldDelegate.times != times ||
      oldDelegate.now != now ||
      oldDelegate.accent != accent ||
      oldDelegate.arcHeight != arcHeight;
}
