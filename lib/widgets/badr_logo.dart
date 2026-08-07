import 'package:flutter/material.dart';

/// The Badr mark -- port of the prototype's `logoEl()`: a full disc with a
/// crescent shadow cut across it and a thin orbital ring, drawn in a 40x40
/// box and scaled to [size].
class BadrLogo extends StatelessWidget {
  final double size;
  final Color color;

  const BadrLogo({super.key, this.size = 30, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BadrLogoPainter(color)),
    );
  }
}

class _BadrLogoPainter extends CustomPainter {
  final Color color;
  const _BadrLogoPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 40, size.height / 40);

    canvas.drawCircle(
      const Offset(20, 20),
      14.5,
      Paint()..color = color.withValues(alpha: 0.95),
    );

    // The crescent: the lit disc minus the shadowed lune.
    final crescent = Path()
      ..moveTo(28, 7.4)
      ..arcToPoint(
        const Offset(28, 32.6),
        radius: const Radius.circular(14.5),
        clockwise: false,
      )
      ..arcToPoint(
        const Offset(28, 7.4),
        radius: const Radius.circular(14.5),
        largeArc: true,
      )
      ..close();
    canvas.drawPath(crescent, Paint()..color = Colors.black.withValues(alpha: 0.3));

    canvas.drawCircle(
      const Offset(20, 20),
      18.3,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = color.withValues(alpha: 0.3),
    );
  }

  @override
  bool shouldRepaint(covariant _BadrLogoPainter old) => old.color != color;
}
