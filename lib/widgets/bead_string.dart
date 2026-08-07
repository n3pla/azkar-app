import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The four bead treatments from the Badr Lite prototype's `beadEl()`,
/// cycled by the Tasbih screen's design button.
enum BeadDesign { dots, rings, pearls, bars }

/// The tasbih bead helix: beads strung along a sine thread running down the
/// screen, with a 1px thread path connecting them.
///
/// The prototype lays the string out in a fixed 370x690 phone canvas; this
/// paints in those same virtual coordinates and scales uniformly to whatever
/// box it is given, so bead circles stay round on any screen size.
///
/// Beads are spaced by *arc length*, not by the curve's parameter. Spacing the
/// parameter evenly (what this did originally) bunches beads where the wave
/// turns and stretches them on the straights, which is what made the 100-bead
/// string read as a lopsided clump.
class BeadString extends StatelessWidget {
  /// How many beads (the current dhikr's target).
  final int target;

  /// How many are already counted.
  final int count;

  final BeadDesign design;

  /// "misbaha" nudges each bead perpendicular to the thread so the string
  /// reads hand-strung rather than mathematical; false leaves it exact.
  final bool misbaha;

  /// The sine amplitude in virtual px: how far the string swings from the
  /// centre axis.
  final double amplitude;

  /// How many half-waves the string makes. Whole numbers keep the curve
  /// symmetric: it leaves the top on the centre axis and returns to it at the
  /// bottom instead of trailing off to one side.
  final double turns;

  const BeadString({
    super.key,
    required this.target,
    required this.count,
    this.design = BeadDesign.dots,
    this.misbaha = true,
    this.amplitude = 62,
    this.turns = 2,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _BeadPainter(
        target: target,
        count: count,
        design: design,
        misbaha: misbaha,
        amplitude: amplitude,
        turns: turns,
      ),
    );
  }
}

class _BeadPainter extends CustomPainter {
  final int target;
  final int count;
  final BeadDesign design;
  final bool misbaha;
  final double amplitude;
  final double turns;

  _BeadPainter({
    required this.target,
    required this.count,
    required this.design,
    required this.misbaha,
    required this.amplitude,
    required this.turns,
  });

  // The prototype's canvas.
  static const _vw = 370.0;
  static const _vh = 690.0;
  // Vertical band the string lives in: below the dhikr heading, above the
  // count and the round panel.
  static const _top = 196.0;

  /// Samples used to measure the curve before beads are placed on it.
  static const _samples = 1200;

  static final _counted = Colors.white.withValues(alpha: 0.13);
  static final _pending = Colors.white.withValues(alpha: 0.42);
  static const _active = Color(0xFFF2F4F6);

  /// Vertical run for [n] beads: longer strings get more room, capped at what
  /// the canvas can give without running into the count and the round panel.
  static double _runFor(int n) => (250 + n * 2.6).clamp(250.0, 372.0);

  @override
  void paint(Canvas canvas, Size size) {
    final n = target;
    if (n <= 0) return;

    // Uniform scale into the box, then centre the virtual canvas in it.
    final scale = math.min(size.width / _vw, size.height / _vh);
    canvas.save();
    canvas.translate(
      (size.width - _vw * scale) / 2,
      (size.height - _vh * scale) / 2,
    );
    canvas.scale(scale);

    final run = _runFor(n);

    Offset pointAt(double t) => Offset(
      _vw / 2 + math.sin(t * math.pi * turns) * amplitude,
      _top + t * run,
    );

    // Tangent direction at t, used for the misbaha jitter and the perpendicular
    // "bars" design.
    Offset tangentAt(double t) => Offset(
      math.cos(t * math.pi * turns) * amplitude * math.pi * turns,
      run,
    );

    // Measure the curve once, then walk it at a constant step so every bead
    // sits the same distance from its neighbours.
    final points = <Offset>[for (var i = 0; i <= _samples; i++) pointAt(i / _samples)];
    final cumulative = <double>[0];
    for (var i = 1; i < points.length; i++) {
      cumulative.add(cumulative[i - 1] + (points[i] - points[i - 1]).distance);
    }
    final totalLength = cumulative.last;
    final spacing = n < 2 ? 0.0 : totalLength / (n - 1);

    /// The curve parameter at [distance] along the arc.
    double tAtDistance(double distance) {
      if (distance <= 0) return 0;
      if (distance >= totalLength) return 1;
      var lo = 0, hi = cumulative.length - 1;
      while (lo + 1 < hi) {
        final mid = (lo + hi) >> 1;
        if (cumulative[mid] <= distance) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
      final span = cumulative[hi] - cumulative[lo];
      final within = span == 0 ? 0.0 : (distance - cumulative[lo]) / span;
      return (lo + within) / _samples;
    }

    // Bead size follows the spacing, so 33 beads read chunky and 100 read fine
    // -- neither overlaps.
    final radius = (spacing * 0.32).clamp(2.3, 5.4);

    Offset beadAt(int i) {
      final t = n < 2 ? 0.0 : tAtDistance(i * spacing);
      final p = pointAt(t);
      if (!misbaha) return p;
      // Nudge perpendicular to the thread, capped by the bead radius so the
      // "hand-strung" wobble never breaks the line of the string.
      final d = tangentAt(t);
      final len = d.distance == 0 ? 1 : d.distance;
      final off = math.sin(i * 0.31) * radius * 0.55;
      return Offset(p.dx + (d.dy / len) * off, p.dy - (d.dx / len) * off);
    }

    // The thread: drawn from the dense samples, not bead to bead, so it stays a
    // smooth curve however few beads there are.
    final threadPath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i += 8) {
      threadPath.lineTo(points[i].dx, points[i].dy);
    }
    threadPath.lineTo(points.last.dx, points.last.dy);
    canvas.drawPath(
      threadPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.22),
    );

    final activeRadius = radius * 1.5 + 0.8;

    for (var i = 0; i < n; i++) {
      final p = beadAt(i);
      final counted = i < count;
      final active = i == count;
      final tone = counted ? _counted : (active ? _active : _pending);
      final r = active ? activeRadius : radius;

      switch (design) {
        case BeadDesign.rings:
          canvas.drawCircle(
            p,
            r + 0.9,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = active ? 1.6 : 1.2
              ..color = tone,
          );
        case BeadDesign.pearls:
          canvas.drawCircle(
            p,
            r + 1.2,
            Paint()
              ..color = counted
                  ? Colors.white.withValues(alpha: 0.1)
                  : active
                  ? const Color(0xFFFBFCFD)
                  : Colors.white.withValues(alpha: 0.34),
          );
          canvas.drawCircle(
            p,
            r + 1.2,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.6
              ..color = Colors.white.withValues(alpha: counted ? 0.15 : 0.45),
          );
          // Offset specular highlight -- what makes a pearl read as a pearl.
          if (!counted) {
            canvas.drawCircle(
              p + Offset(-r * 0.34, -r * 0.4),
              math.max(r * 0.3, 0.9),
              Paint()
                ..color = Colors.white.withValues(alpha: active ? 0.9 : 0.5),
            );
          }
        case BeadDesign.bars:
          final t = n < 2 ? 0.0 : tAtDistance(i * spacing);
          final d = tangentAt(t);
          final len = d.distance == 0 ? 1 : d.distance;
          final w = r * 1.6 + 1.4;
          canvas.drawLine(
            Offset(p.dx - (d.dy / len) * w, p.dy + (d.dx / len) * w),
            Offset(p.dx + (d.dy / len) * w, p.dy - (d.dx / len) * w),
            Paint()
              ..strokeWidth = active ? 2.4 : 1.8
              ..strokeCap = StrokeCap.round
              ..color = tone,
          );
        case BeadDesign.dots:
          canvas.drawCircle(p, r, Paint()..color = tone);
      }

      if (active) {
        canvas.drawCircle(
          p,
          math.max(activeRadius * 2.1, 9),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = Colors.white.withValues(alpha: 0.5),
        );
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BeadPainter old) =>
      old.target != target ||
      old.count != count ||
      old.design != design ||
      old.misbaha != misbaha ||
      old.amplitude != amplitude ||
      old.turns != turns;
}
