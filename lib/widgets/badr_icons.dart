import 'package:flutter/material.dart';

/// The two home-tile glyphs, traced from the Badr Lite prototype's inline
/// SVGs (`viewBox 0 0 24 24`, 1.5px stroke, round caps and joins). Material's
/// `explore_outlined` / `blur_circular_outlined` are close but not the same
/// drawing, so the tiles drifted from the reference.
class _SvgIcon extends StatelessWidget {
  final double size;
  final Color color;
  final void Function(Canvas canvas, Paint stroke) draw;

  const _SvgIcon({required this.size, required this.color, required this.draw});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(
      painter: _SvgIconPainter(color: color, draw: draw),
    ),
  );
}

class _SvgIconPainter extends CustomPainter {
  final Color color;
  final void Function(Canvas canvas, Paint stroke) draw;

  _SvgIconPainter({required this.color, required this.draw});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    // Everything below is authored in the SVG's own 24x24 coordinate space.
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    draw(canvas, stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SvgIconPainter old) =>
      old.color != color || old.draw != draw;
}

/// Compass ring with a needle -- the prototype's Qibla tile icon.
class QiblaIcon extends StatelessWidget {
  final double size;
  final Color color;
  const QiblaIcon({super.key, this.size = 18, required this.color});

  static void _draw(Canvas canvas, Paint stroke) {
    canvas.drawCircle(const Offset(12, 12), 9, stroke);
    // m15.5 8.5 -2.1 5 -5 2.1 2.1 -5 z
    final needle = Path()
      ..moveTo(15.5, 8.5)
      ..relativeLineTo(-2.1, 5)
      ..relativeLineTo(-5, 2.1)
      ..relativeLineTo(2.1, -5)
      ..close();
    canvas.drawPath(needle, stroke);
  }

  @override
  Widget build(BuildContext context) =>
      _SvgIcon(size: size, color: color, draw: _draw);
}

/// Four-bead cluster -- the prototype's Tasbih tile icon.
class TasbihIcon extends StatelessWidget {
  final double size;
  final Color color;
  const TasbihIcon({super.key, this.size = 18, required this.color});

  static const _beads = [
    Offset(12, 6),
    Offset(17, 12),
    Offset(12, 18),
    Offset(7, 12),
  ];

  static void _draw(Canvas canvas, Paint stroke) {
    for (final bead in _beads) {
      canvas.drawCircle(bead, 2, stroke);
    }
  }

  @override
  Widget build(BuildContext context) =>
      _SvgIcon(size: size, color: color, draw: _draw);
}
