import 'package:flutter/material.dart';

/// Three concentric mihrab-arch outlines, bleeding off the top of the Home
/// hero -- CSS-border shapes in the design handoff, replacing the old
/// photographic marble/arch artwork entirely. Purely decorative; sits behind
/// the hero's real content.
class MihrabArches extends StatelessWidget {
  final Color color;

  const MihrabArches({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          _arch(width: 210, height: 300, radius: 105, opacity: 0.5, offset: -70),
          _arch(width: 152, height: 250, radius: 76, opacity: 0.42, offset: -60),
          _arch(width: 96, height: 200, radius: 48, opacity: 0.32, offset: -50),
        ],
      ),
    );
  }

  Widget _arch({
    required double width,
    required double height,
    required double radius,
    required double opacity,
    required double offset,
  }) {
    return Positioned(
      top: offset,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          border: Border.all(color: color.withValues(alpha: opacity)),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(radius),
            topRight: Radius.circular(radius),
          ),
        ),
      ),
    );
  }
}
