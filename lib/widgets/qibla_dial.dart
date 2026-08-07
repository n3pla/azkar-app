import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// The Qibla compass card: a degree-ticked ring that rotates with the device,
/// a beam swept from the hub to the Qibla bearing, and the Kaaba riding the
/// ring at that bearing.
///
/// Sized by its parent rather than a fixed box -- the screen gives it
/// everything it has, which is what makes this read as an instrument rather
/// than a widget sitting in a card.
class QiblaDial extends StatelessWidget {
  final double heading;

  /// Signed, -180..180: qiblaBearing - heading.
  final double delta;
  final bool aligned;
  final Color accent;

  const QiblaDial({
    super.key,
    required this.heading,
    required this.delta,
    required this.aligned,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _QiblaDialPainter(
      heading: heading,
      delta: delta,
      aligned: aligned,
      accent: accent,
    ),
  );
}

class _QiblaDialPainter extends CustomPainter {
  final double heading;
  final double delta;
  final bool aligned;
  final Color accent;

  _QiblaDialPainter({
    required this.heading,
    required this.delta,
    required this.aligned,
    required this.accent,
  });

  /// Radians; the beam's half-width.
  static const _spread = 0.11;
  static const _cardinals = ['N', 'E', 'S', 'W'];

  Offset _polar(double r, double radians) =>
      Offset(math.sin(radians) * r, -math.cos(radians) * r);

  @override
  void paint(Canvas canvas, Size size) {
    // The Kaaba rides just inside the ring, so the ring itself can use nearly
    // the whole box.
    final r = math.min(size.width, size.height) / 2 - 26;
    if (r <= 0) return;

    canvas.translate(size.width / 2, size.height / 2);
    final dir = delta * math.pi / 180;

    _drawTicks(canvas, r);

    // The beam, under the ring: a wedge from the hub out to the bearing,
    // brightest at the hub.
    final p1 = _polar(r, dir - _spread);
    final p2 = _polar(r, dir + _spread);
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(p1.dx, p1.dy)
        ..arcToPoint(p2, radius: Radius.circular(r), clockwise: true)
        ..close(),
      Paint()
        ..shader = ui.Gradient.radial(Offset.zero, r, [
          (aligned ? accent : Colors.white).withValues(alpha: 0.30),
          (aligned ? accent : Colors.white).withValues(alpha: 0.02),
        ]),
    );

    // The needle. The wedge alone reads as a smudge at a glance; the line is
    // what actually points.
    canvas.drawLine(
      Offset.zero,
      _polar(r - 4, dir),
      Paint()
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = aligned ? accent : Colors.white.withValues(alpha: 0.62),
    );

    // The ring. It brightens to the accent when you are facing the Qibla --
    // the one moment the screen has anything to say.
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = aligned ? 2.4 : 1.4
        ..color = aligned ? accent : Colors.white.withValues(alpha: 0.34),
    );

    // Cardinal letters ride the compass card, so they counter-rotate with the
    // device heading.
    for (var i = 0; i < 4; i++) {
      final angle = i * 90.0 - heading;
      _drawLetter(
        canvas,
        _cardinals[i],
        _polar(r - 24, angle * math.pi / 180),
        angle,
        i == 0,
      );
    }

    // The hub: a small ring, filled only when aligned.
    canvas.drawCircle(
      Offset.zero,
      4.5,
      Paint()
        ..style = aligned ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = aligned ? accent : Colors.white.withValues(alpha: 0.5),
    );

    _drawKaaba(canvas, r, dir);
  }

  /// A tick every 5°, longer every 45°. This is what makes the ring read as a
  /// compass card turning under the phone rather than a decorative circle.
  void _drawTicks(Canvas canvas, double r) {
    final minor = Paint()
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.2);
    final major = Paint()
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.45);

    for (var degrees = 0; degrees < 360; degrees += 5) {
      final isMajor = degrees % 45 == 0;
      final angle = (degrees - heading) * math.pi / 180;
      final length = isMajor ? 11.0 : 5.0;
      canvas.drawLine(
        _polar(r - length, angle),
        _polar(r, angle),
        isMajor ? major : minor,
      );
    }
  }

  /// The Kaaba: an accent tile on the ring at the bearing, tilted slightly so
  /// it reads as an object rather than a map pin.
  void _drawKaaba(Canvas canvas, double r, double dir) {
    final center = _polar(r, dir);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(delta * 0.1 * math.pi / 180);

    const side = 26.0;
    if (aligned) {
      canvas.drawCircle(
        Offset.zero,
        side,
        Paint()
          ..color = accent.withValues(alpha: 0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: side, height: side),
        const Radius.circular(2),
      ),
      Paint()..color = accent,
    );

    final door = Rect.fromLTWH(-6.5, -5, 13, 10.5);
    canvas.drawRect(
      door,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
    // The kiswah band across the top.
    canvas.drawLine(
      const Offset(-6.5, -3.5),
      const Offset(6.5, -3.5),
      Paint()
        ..strokeWidth = 1
        ..color = Colors.black.withValues(alpha: 0.3),
    );

    canvas.restore();
  }

  void _drawLetter(
    Canvas canvas,
    String text,
    Offset pos,
    double rotationDeg,
    bool isNorth,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          // North is the one bearing worth reading at a glance.
          color: Colors.white.withValues(alpha: isNorth ? 0.75 : 0.34),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(rotationDeg * math.pi / 180);
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _QiblaDialPainter old) =>
      old.heading != heading ||
      old.delta != delta ||
      old.aligned != aligned ||
      old.accent != accent;
}
