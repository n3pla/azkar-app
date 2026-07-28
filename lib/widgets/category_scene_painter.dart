import 'package:flutter/material.dart';
import '../theme/category_style.dart';

/// Paints a small original flat-illustration scene (hills + sun/moon/stars)
/// used as a category card background. Deliberately simple geometric shapes
/// (no external art assets) so there is no illustration-licensing question.
class CategoryScenePainter extends CustomPainter {
  final CategoryStyle style;

  const CategoryScenePainter(this.style);

  @override
  void paint(Canvas canvas, Size size) {
    switch (style.scene) {
      case CategoryScene.sunrise:
        _paintSun(canvas, size, center: Offset(size.width * 0.78, size.height * 0.32), radius: size.height * 0.22, color: const Color(0xFFFFD166));
        break;
      case CategoryScene.sunset:
        _paintSun(canvas, size, center: Offset(size.width * 0.75, size.height * 0.55), radius: size.height * 0.26, color: const Color(0xFFFF8C42));
        break;
      case CategoryScene.night:
        _paintMoonAndStars(canvas, size);
        break;
      case CategoryScene.warm:
        _paintSoftGlow(canvas, size);
        break;
    }
    _paintHills(canvas, size);
  }

  void _paintSun(
    Canvas canvas,
    Size size, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);
    canvas.drawCircle(center, radius * 1.6, glowPaint);

    canvas.drawCircle(center, radius, Paint()..color = color);
  }

  void _paintMoonAndStars(Canvas canvas, Size size) {
    final moonCenter = Offset(size.width * 0.76, size.height * 0.3);
    final moonRadius = size.height * 0.2;

    canvas.drawCircle(
      moonCenter,
      moonRadius,
      Paint()..color = const Color(0xFFF3EAD3),
    );
    canvas.drawCircle(
      moonCenter.translate(moonRadius * 0.45, -moonRadius * 0.15),
      moonRadius * 0.85,
      Paint()..color = style.skyColors.last,
    );

    final starPositions = <Offset>[
      Offset(size.width * 0.15, size.height * 0.2),
      Offset(size.width * 0.30, size.height * 0.45),
      Offset(size.width * 0.45, size.height * 0.15),
      Offset(size.width * 0.55, size.height * 0.35),
      Offset(size.width * 0.20, size.height * 0.6),
      Offset(size.width * 0.62, size.height * 0.12),
    ];
    final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    for (final pos in starPositions) {
      canvas.drawCircle(pos, 1.6, starPaint);
    }
  }

  void _paintSoftGlow(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.8, size.height * 0.25);
    final glowPaint = Paint()
      ..color = const Color(0xFFD4AF37).withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);
    canvas.drawCircle(center, size.height * 0.35, glowPaint);
  }

  void _paintHills(Canvas canvas, Size size) {
    final farHill = Path()
      ..moveTo(0, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.55,
        size.width * 0.65,
        size.height * 0.7,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.8,
        size.width,
        size.height * 0.65,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(farHill, Paint()..color = style.hillColorFar);

    final nearHill = Path()
      ..moveTo(0, size.height * 0.9)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.72,
        size.width * 0.7,
        size.height * 0.88,
      )
      ..quadraticBezierTo(
        size.width * 0.9,
        size.height * 0.98,
        size.width,
        size.height * 0.85,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(nearHill, Paint()..color = style.hillColorNear);
  }

  @override
  bool shouldRepaint(covariant CategoryScenePainter oldDelegate) =>
      oldDelegate.style != style;
}
