import 'package:flutter/material.dart';

/// A single mihrab-arch outline bleeding off the top of the Home hero --
/// a CSS-border shape, replacing the old photographic marble/arch artwork.
/// Purely decorative; sits behind the hero's real content. Pared down from
/// three concentric arches to one for a quieter, less ornamental hero.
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
          _arch(
            width: 210,
            height: 300,
            radius: 105,
            opacity: 0.28,
            offset: -70,
          ),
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
