import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/theme_controller.dart';
import '../theme/sky_theme.dart';

/// The Badr Lite design's defining background: a full-bleed gradient that
/// shifts with the time of day, faint stars at night, and a glowing sun that
/// arcs across the sky between sunrise and sunset. Port of the prototype's
/// `skyEl()`. Mount this once behind the whole app shell so every tab sits
/// on the same live sky.
class LiveSkyBackground extends StatelessWidget {
  /// Pins the sky to a given minute-of-day instead of the live clock, so
  /// `test/live_sky_golden_test.dart` can render every hour of the day
  /// without reaching into [ThemeController]'s private timer.
  @visibleForTesting
  final int? minutesOverride;

  const LiveSkyBackground({super.key, this.minutesOverride});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();

    // A flat background is the gradient and nothing else: no sun, no stars, no
    // horizon haze, and no darkening scrim -- these schemes are already dark
    // enough for the glass cards to read against.
    if (!theme.isLiveSky && minutesOverride == null) {
      final colors = theme.background.colors;
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.34, 0.7, 1],
            colors: [colors.zenith, colors.upper, colors.lower, colors.horizon],
          ),
        ),
      );
    }

    final m = minutesOverride ?? theme.minutesOfDay;
    final palette = theme.skyPalette;
    // Not `theme.sky`: that is hardwired to the controller's own clock, which
    // would leave the gradient on the live time while the sun honours the
    // override.
    final sky = computeSky(m, palette);
    final sun = sunPos(m);

    final starOp = m < 310
        ? (0.9 - m / 250).clamp(0.0, 1.0)
        : m > 1240
        ? ((m - 1240) / 160).clamp(0.0, 0.9)
        : 0.0;

    return Stack(
      fit: StackFit.expand,
      children: [
        // The four-stop vertical gradient: zenith -> upper -> lower -> horizon.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.30, 0.65, 1],
              colors: [sky.zenith, sky.upper, sky.lower, sky.horizon],
            ),
          ),
        ),
        if (starOp > 0)
          for (var i = 0; i < skyStars.length; i++)
            _Star(
              xPercent: skyStars[i][0],
              yPercent: skyStars[i][1],
              size: i % 5 == 0 ? 2 : 1.5,
              opacity: starOp * (0.3 + (i % 5) * 0.14),
            ),
        if (sun != null && sun.alt < 0.35)
          _HorizonHaze(tint: sunTint(m, sun.alt, palette)),
        if (sun != null)
          // Safe to isolate now that the bloom composites with plain srcOver:
          // it no longer has to blend against the sky gradient underneath.
          RepaintBoundary(child: _SunOrb(m: m, sun: sun, palette: palette)),
        // Darkening scrim so foreground glass cards keep contrast at every
        // time of day, same as the prototype.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.45, 1],
              colors: [Color(0x2E000000), Color(0x52000000), Color(0x94000000)],
            ),
          ),
        ),
      ],
    );
  }
}

class _Star extends StatelessWidget {
  final double xPercent, yPercent, size, opacity;
  const _Star({
    required this.xPercent,
    required this.yPercent,
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment(xPercent / 50 - 1, yPercent / 50 - 1),
      child: Opacity(
        opacity: opacity,
        child: Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _HorizonHaze extends StatelessWidget {
  final Color tint;
  const _HorizonHaze({required this.tint});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        widthFactor: 1,
        heightFactor: 0.45,
        // The prototype's `filter: blur(8px)`, whose argument is the Gaussian
        // standard deviation itself.
        child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  tint.withValues(alpha: 0.55),
                  tint.withValues(alpha: 0.15),
                  tint.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SunOrb extends StatelessWidget {
  final int m;
  final SunPosition sun;
  final SkyPalette palette;
  const _SunOrb({required this.m, required this.sun, required this.palette});

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _SunGlowPainter(
      sun: sun,
      tint: sunTint(m, sun.alt, palette),
      core: sunCore(palette),
    ),
  );
}

/// The ambient bloom around the sun: a direct transcription of the five
/// stacked `orb()` divs in the prototype's `skyEl()`.
///
/// Each orb there is a square div of side `S` with `border-radius: 50%`, a
/// `radial-gradient(circle, ...)` background and a `filter: blur(Npx)`. Three
/// CSS details decide whether this looks like the design or like a flat
/// sticker, and all three are reproduced by [_orb]:
///
///  * **They composite with plain `srcOver`.** An earlier version screened
///    them onto the sky to avoid muddiness. Screen only ever lightens, so over
///    a bright daytime sky it pushed the whole bloom toward white and flattened
///    the falloff into a visible disc.
///  * **`radial-gradient(circle, ...)` defaults to `farthest-corner`,** so a
///    stop at 100% sits at `S/2 * sqrt2`, not at the circle's edge. The
///    `border-radius` then clips at `S/2`. That is why the prototype's stops
///    end at 70-72%: that lands the transparent stop right about at the clip
///    boundary, so the orb has no edge. Shading the gradient over the drawn
///    radius instead squeezes it inward by a factor of sqrt2 and hands the
///    circle a hard rim.
///  * **CSS blurs the rendered element,** gradient body included. A
///    `MaskFilter` only blurs the shape's coverage mask, which is nearly a
///    no-op here since these gradients are already fully transparent well
///    inside the circle's edge. A real pixel blur is needed.
///
/// The two CSS blur conventions differ and both appear here: `filter: blur(N)`
/// is a standard deviation of N, while a `box-shadow` blur radius of N is a
/// deviation of N/2.
class _SunGlowPainter extends CustomPainter {
  final SunPosition sun;
  final Color tint;
  final List<Color> core;

  _SunGlowPainter({required this.sun, required this.tint, required this.core});

  /// `radial-gradient(circle, ...)`'s default `farthest-corner` extent, as a
  /// multiple of the clipped circle's radius.
  static const _farthestCorner = 1.4142135623730951;

  @override
  void paint(Canvas canvas, Size size) {
    // The prototype's `transparent` stop. CSS `transparent` is transparent
    // *black*, but CSS interpolates gradients with premultiplied alpha, so the
    // hue holds all the way out and only alpha ramps. Skia interpolates
    // unpremultiplied, where a literal transparent black would drag the RGB
    // toward black as it fades and leave the halo measurably dimmer than the
    // design across its whole outer half. A transparent tint is what actually
    // reproduces the CSS result.
    final transparent = tint.withValues(alpha: 0);

    // Percent-of-container, matching the prototype's
    // `left: x%; top: y%; transform: translate(-50%,-50%)`.
    final center = Offset(size.width * sun.x / 100, size.height * sun.y / 100);
    final glow = 280 + (1 - sun.alt) * 200;

    // ponytail: one saveLayer per orb, five per paint. Fine here -- the sky
    // repaints once a minute behind a RepaintBoundary. If it ever shows up in
    // a frame profile, bake the outer two into a single pre-blurred gradient.
    void orb(
      double diameter,
      List<Color> colors,
      List<double> stops,
      double blurPx, {
      // The prototype's `box-shadow: 0 0 <blur>px <spread>px rgba(sr,.55)` on
      // the core orb, drawn inside the same layer because a CSS `filter`
      // blurs an element's shadow along with it.
      double shadowBlurPx = 0,
      double shadowSpread = 0,
    }) {
      final radius = diameter / 2;
      // `filter: blur(N)` takes the standard deviation directly. Only
      // `box-shadow`'s blur *radius* is twice the deviation -- hence the /2
      // below but not here. Measured, not assumed: a step edge under
      // `filter: blur(20px)` reaches 84% exactly 19-20px out.
      final sigma = blurPx;
      final reach = radius + shadowSpread + 3 * (sigma + shadowBlurPx / 2);

      canvas.saveLayer(
        Rect.fromCircle(center: center, radius: reach),
        Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      );
      if (shadowBlurPx > 0) {
        canvas.drawCircle(
          center,
          radius + shadowSpread,
          Paint()
            ..color = tint.withValues(alpha: 0.55)
            ..maskFilter = MaskFilter.blur(
              BlurStyle.normal,
              shadowBlurPx / 2,
            ),
        );
      }
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(colors: colors, stops: stops).createShader(
            Rect.fromCircle(center: center, radius: radius * _farthestCorner),
          ),
      );
      canvas.restore();
    }

    orb(
      glow * 2.6,
      [tint.withValues(alpha: 0.16), tint.withValues(alpha: 0.05), transparent],
      const [0, 0.42, 0.70],
      80,
    );
    orb(
      glow * 1.6,
      [tint.withValues(alpha: 0.34), tint.withValues(alpha: 0.11), transparent],
      const [0, 0.46, 0.72],
      56,
    );
    orb(
      280,
      [tint.withValues(alpha: 0.72), tint.withValues(alpha: 0.24), transparent],
      const [0, 0.46, 0.72],
      38,
    );
    orb(
      120,
      [core[2], tint.withValues(alpha: 0.9), transparent],
      const [0, 0.58, 1],
      18,
    );
    orb(
      52,
      [core[0], core[1], tint],
      const [0, 0.42, 1],
      7,
      shadowBlurPx: 70,
      shadowSpread: 26,
    );
  }

  @override
  bool shouldRepaint(covariant _SunGlowPainter old) =>
      old.sun.x != sun.x ||
      old.sun.y != sun.y ||
      old.sun.alt != sun.alt ||
      old.tint != tint;
}
