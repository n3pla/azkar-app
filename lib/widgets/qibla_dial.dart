import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/accent_theme.dart';

/// The 216x216 precision Qibla instrument from the design handoff: a tick
/// dial that rotates with device heading (like a physical compass card),
/// plus a needle/Kaaba marker that stay fixed relative to the bearing delta
/// since that value is already heading-relative.
class QiblaDial extends StatelessWidget {
  final double heading;
  final double delta; // signed, -180..180: qiblaBearing - heading
  final bool aligned;
  final AppTokens tokens;

  const QiblaDial({
    super.key,
    required this.heading,
    required this.delta,
    required this.aligned,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 216,
      height: 216,
      child: CustomPaint(
        painter: _QiblaDialPainter(
          heading: heading,
          delta: delta,
          aligned: aligned,
          tokens: tokens,
        ),
      ),
    );
  }
}

class _QiblaDialPainter extends CustomPainter {
  final double heading;
  final double delta;
  final bool aligned;
  final AppTokens tokens;

  _QiblaDialPainter({
    required this.heading,
    required this.delta,
    required this.aligned,
    required this.tokens,
  });

  static const _cardinals = ['N', 'E', 'S', 'W'];

  Offset _polar(double r, double angleDeg) {
    final a = angleDeg * math.pi / 180;
    return Offset(r * math.sin(a), -r * math.cos(a));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);

    // Outer/inner reference circles -- fixed frame.
    canvas.drawCircle(
      Offset.zero,
      104,
      Paint()
        ..color = tokens.acc.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawCircle(
      Offset.zero,
      78,
      Paint()
        ..color = tokens.text.withValues(alpha: 0.09)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Ticks + cardinal letters rotate together with the device heading, like
    // a physical compass card.
    canvas.save();
    canvas.rotate(-heading * math.pi / 180);
    for (var i = 0; i < 36; i++) {
      final angle = i * 10.0;
      final major = i % 9 == 0;
      final len = major ? 12.0 : 5.0;
      final from = _polar(104 - len, angle);
      final to = _polar(104, angle);
      canvas.drawLine(
        from,
        to,
        Paint()
          ..color = tokens.acc2.withValues(alpha: major ? 0.9 : 0.28)
          ..strokeWidth = major ? 1.8 : 1,
      );
    }
    for (var i = 0; i < 4; i++) {
      final pos = _polar(88, i * 90.0);
      _drawLetter(
        canvas,
        _cardinals[i],
        pos,
        i * 90.0,
        opacity: i == 0 ? 1 : 0.55,
      );
    }
    canvas.restore();

    // Remaining-turn arc, fixed frame (delta is already heading-relative).
    if (delta.abs() >= 5) {
      final rect = Rect.fromCircle(center: Offset.zero, radius: 96);
      final startAngle = -math.pi / 2;
      final sweep = delta * math.pi / 180;
      canvas.drawArc(
        rect,
        startAngle,
        sweep,
        false,
        Paint()
          ..color = tokens.acc.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    // Needle + Kaaba marker -- fixed frame, rotated by delta only.
    canvas.save();
    canvas.rotate(delta * math.pi / 180);

    final needlePaint = Paint()
      ..color = tokens.acc2
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, _polar(78, 0), needlePaint);
    canvas.drawLine(
      Offset.zero,
      _polar(38, 180),
      Paint()
        ..color = tokens.text.withValues(alpha: 0.26)
        ..strokeWidth = 1.4,
    );
    final headPath = Path()
      ..moveTo(_polar(86, 0).dx, _polar(86, 0).dy)
      ..lineTo(_polar(80, -8).dx, _polar(80, -8).dy)
      ..lineTo(_polar(80, 8).dx, _polar(80, 8).dy)
      ..close();
    canvas.drawPath(
      headPath,
      Paint()
        ..color = tokens.acc2
        ..style = PaintingStyle.fill,
    );

    final kaabaCenter = _polar(100, 0);
    canvas.save();
    canvas.translate(kaabaCenter.dx, kaabaCenter.dy);
    final kaabaRect = Rect.fromCenter(center: Offset.zero, width: 14, height: 14);
    canvas.drawRect(
      kaabaRect,
      Paint()
        ..color = tokens.acc
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawLine(
      Offset(-7, -2),
      Offset(7, -2),
      Paint()
        ..color = tokens.acc
        ..strokeWidth = 3,
    );
    canvas.restore();

    canvas.restore();

    canvas.drawCircle(Offset.zero, 2.5, Paint()..color = tokens.acc2);
  }

  void _drawLetter(Canvas canvas, String text, Offset pos, double rotationDeg,
      {required double opacity}) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: tokens.acc2.withValues(alpha: opacity),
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
  bool shouldRepaint(covariant _QiblaDialPainter oldDelegate) =>
      oldDelegate.heading != heading ||
      oldDelegate.delta != delta ||
      oldDelegate.aligned != aligned;
}
