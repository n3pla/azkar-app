import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Wraps the whole app and plays a circular-reveal transition (expanding
/// outward from a given screen position) whenever a theme change (dark/light
/// or accent color) is routed through [reveal] instead of applied directly.
/// Degrades to an instant swap if the snapshot capture fails for any reason
/// -- the actual theme change always happens either way, this only decides
/// how it's presented.
class SkinTransitionOverlay extends StatefulWidget {
  final Widget child;

  const SkinTransitionOverlay({super.key, required this.child});

  static SkinTransitionOverlayState of(BuildContext context) {
    final state = context
        .findAncestorStateOfType<SkinTransitionOverlayState>();
    assert(state != null, 'No SkinTransitionOverlay ancestor found');
    return state!;
  }

  @override
  State<SkinTransitionOverlay> createState() => SkinTransitionOverlayState();
}

class SkinTransitionOverlayState extends State<SkinTransitionOverlay>
    with SingleTickerProviderStateMixin {
  final GlobalKey _boundaryKey = GlobalKey();
  late final AnimationController _controller;

  ui.Image? _snapshot;
  Offset? _origin;
  double _maxRadius = 0;

  @override
  void initState() {
    super.initState();
    // Created eagerly here, not lazily on first use -- a lazy `late final`
    // initializer would otherwise construct the controller (and look up a
    // TickerMode ancestor) whenever `_controller` was first touched, which
    // could be as late as dispose() if reveal() was never called, and by
    // then the element is no longer active.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  /// Captures the current on-screen appearance, applies [applyChange] (which
  /// should trigger the actual theme swap), then animates that captured
  /// snapshot shrinking away from [origin] to reveal the new theme
  /// underneath -- rather than animating the new theme growing in, since the
  /// snapshot is a still image and doesn't need its own rebuilds mid-animation.
  Future<void> reveal({
    required Offset origin,
    required VoidCallback applyChange,
  }) async {
    ui.Image? image;
    try {
      final boundary =
          _boundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('No repaint boundary mounted');
      image = await boundary.toImage(
        pixelRatio: MediaQuery.devicePixelRatioOf(context),
      );
      final size = boundary.size;
      final dx = [origin.dx, size.width - origin.dx].reduce(
        (a, b) => a > b ? a : b,
      );
      final dy = [origin.dy, size.height - origin.dy].reduce(
        (a, b) => a > b ? a : b,
      );
      final maxRadius = math.sqrt(dx * dx + dy * dy);

      applyChange();
      if (!mounted) {
        image.dispose();
        return;
      }
      setState(() {
        _snapshot = image;
        _origin = origin;
        _maxRadius = maxRadius;
      });
      final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      if (reduceMotion) {
        _controller.value = 1;
      } else {
        await _controller.forward(from: 0);
      }
    } catch (_) {
      // Snapshot/animation failed for any reason -- still apply the change,
      // just without the visual flourish.
      image?.dispose();
      applyChange();
    } finally {
      if (mounted) {
        final old = _snapshot;
        setState(() {
          _snapshot = null;
          _origin = null;
        });
        old?.dispose();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _snapshot?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    final origin = _origin;
    return Stack(
      children: [
        RepaintBoundary(key: _boundaryKey, child: widget.child),
        if (snapshot != null && origin != null)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final radius =
                      Curves.easeInOut.transform(_controller.value) *
                      _maxRadius;
                  return ClipPath(
                    clipper: _InvertedCircleClipper(
                      center: origin,
                      radius: radius,
                    ),
                    child: RawImage(
                      image: snapshot,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _InvertedCircleClipper extends CustomClipper<Path> {
  final Offset center;
  final double radius;

  _InvertedCircleClipper({required this.center, required this.radius});

  @override
  Path getClip(Size size) {
    // Recomputed every animation frame (~36 times over 600ms), so this must
    // stay cheap. PathOperation.difference runs a full boolean path
    // subtraction each call -- expensive enough on a full-screen clip to
    // visibly jank the reveal. The even-odd fill rule gives the same
    // "rect with a circular hole" shape for free: the rasterizer just
    // XORs the two sub-paths' coverage, no boolean-geometry pass needed.
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(covariant _InvertedCircleClipper oldClipper) =>
      oldClipper.center != center || oldClipper.radius != radius;
}
