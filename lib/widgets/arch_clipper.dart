import 'package:flutter/material.dart';

/// Clips to (an approximation of) the transparent window opening in
/// `card_frame.png`, so a photo placed behind the frame shows only through
/// the arch rather than as a visible rectangle around it.
///
/// The proportions below were measured directly from
/// `assets/skins/stone/card_frame.png` by scanning its alpha channel at
/// several row heights (not eyeballed) -- window sides at ~18.6%/81.9% of
/// width, springline (where the curve becomes straight) at ~47% of height,
/// apex at ~12% of height. The clip intentionally extends straight down to
/// the full card height rather than stopping at the window's real bottom
/// edge (~86%): anything past that is covered by the frame's opaque base
/// when the frame is drawn on top, so there's no need to match it exactly.
class ArchClipper extends CustomClipper<Path> {
  const ArchClipper();

  @override
  Path getClip(Size size) {
    final left = size.width * 0.186;
    final right = size.width * 0.819;
    final centerX = (left + right) / 2;
    final springlineY = size.height * 0.47;
    final apexY = size.height * 0.12;

    return Path()
      ..moveTo(left, size.height)
      ..lineTo(left, springlineY)
      ..quadraticBezierTo(left, apexY, centerX, apexY)
      ..quadraticBezierTo(right, apexY, right, springlineY)
      ..lineTo(right, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant ArchClipper oldClipper) => false;
}
