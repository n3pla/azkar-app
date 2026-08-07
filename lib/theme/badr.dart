import 'dart:ui';

import 'package:flutter/material.dart';

/// The Badr Lite design's shared surface + type language, taken straight
/// from the prototype's inline styles so screens stop inventing their own.
///
/// There is no fixed palette in this design: the accent comes from the live
/// sky, and everything else is white at an opacity over black glass.
class Badr {
  Badr._();

  // Text.
  static const textPrimary = Color(0xFFFFFFFF);
  static final textSecondary = Colors.white.withValues(alpha: 0.72);
  static final textTertiary = Colors.white.withValues(alpha: 0.42);
  static final textQuaternary = Colors.white.withValues(alpha: 0.3);

  // Glass.
  static final glassFill = Colors.black.withValues(alpha: 0.26);
  static final glassFillStrong = Colors.black.withValues(alpha: 0.42);
  static final glassBorder = Colors.white.withValues(alpha: 0.1);
  static final hairline = Colors.white.withValues(alpha: 0.06);

  /// Section eyebrow: 10-11px / 500 / .12-.14em / uppercase.
  static TextStyle eyebrow({
    double size = 10,
    Color? color,
    double tracking = 0.12,
  }) => TextStyle(
    fontSize: size,
    height: 1,
    fontWeight: FontWeight.w500,
    letterSpacing: size * tracking,
    color: color ?? textTertiary,
  );

  /// Row label: 13-14px / 400-500.
  static TextStyle label({
    double size = 13.5,
    FontWeight weight = FontWeight.w500,
    Color? color,
  }) => TextStyle(
    fontSize: size,
    height: 1.2,
    fontWeight: weight,
    color: color ?? textPrimary,
  );

  /// Sub-label: 10.5-11.5px / 300.
  static TextStyle sub({double size = 11, Color? color}) => TextStyle(
    fontSize: size,
    height: 1.2,
    fontWeight: FontWeight.w300,
    color: color ?? Colors.white.withValues(alpha: 0.4),
  );
}

/// A glass surface: translucent black fill, hairline border, backdrop blur.
/// Every card, tile and button in the design is one of these. [active]
/// raises the fill and switches the border to the accent.
class BadrGlass extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double blur;
  final bool active;
  final Color? accent;
  final Color? fill;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final AlignmentGeometry? alignment;

  const BadrGlass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
    this.radius = 18,
    this.blur = 10,
    this.active = false,
    this.accent,
    this.fill,
    this.onTap,
    this.onLongPress,
    this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    final border = active && accent != null ? accent! : Badr.glassBorder;

    Widget surface = Container(
      padding: padding,
      alignment: alignment,
      decoration: BoxDecoration(
        color: fill ?? (active ? Badr.glassFillStrong : Badr.glassFill),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
      ),
      child: child,
    );

    if (onTap != null || onLongPress != null) {
      // The card *wraps* its ink rather than stacking an overlay on top of it.
      // An overlay is hit-tested before the card's own children, so it
      // swallowed every tap meant for something inside -- which is why a
      // chapter row inside an expanded hadith card only ever collapsed the
      // card instead of opening. As an ancestor, this still catches taps on
      // padding and plain text, while an inner InkWell or GestureDetector
      // wins the gesture arena as the deeper competitor.
      surface = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          onLongPress: onLongPress,
          child: surface,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: surface,
      ),
    );
  }
}

/// The circular back control used by every pushed full-screen reader. Lived as
/// a private copy in quran_screen.dart until Qibla needed the same one.
class BadrBackButton extends StatelessWidget {
  final VoidCallback onTap;
  final double size;

  const BadrBackButton({super.key, required this.onTap, this.size = 34});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.black.withValues(alpha: 0.32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Icon(
        Icons.arrow_back,
        size: size * 0.47,
        color: const Color(0xB8FFFFFF),
      ),
    ),
  );
}
