import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/accent_theme.dart';
import '../theme/app_theme.dart';

/// The repeated "1px border + soft glow shadow" container from the Badr Lite
/// design -- used for the home hero, stat cards, active tiles, etc.
/// [active] switches the border from `--div` to `--acc` and turns the glow
/// on; inactive cards keep a plain hairline with no shadow.
///
/// Set [glass] to true for the frosted-glass card look (translucent fill +
/// backdrop blur) used across the restyled screens; false keeps the older
/// flat/opaque fill for screens that haven't been restyled onto glass yet.
class GlowCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool active;
  final double glowBlur;
  final Color? fill;
  final BorderRadiusGeometry borderRadius;
  final bool glass;
  final double blurSigma;

  const GlowCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.active = false,
    this.glowBlur = 22,
    this.fill,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.card)),
    this.glass = false,
    this.blurSigma = 12,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppTokensExtension>()?.tokens ??
        buildTheme(Theme.of(context).colorScheme.primary, true);

    final decoratedChild = Container(
      padding: padding,
      decoration: BoxDecoration(
        // Glass in this design is black, not an accent tint: every card is
        // rgba(0,0,0,.26) over the sky, raised to .42 when active.
        color:
            fill ??
            (glass
                ? Colors.black.withValues(alpha: active ? 0.42 : 0.26)
                : t.tile),
        borderRadius: borderRadius,
        border: Border.all(
          color: active
              ? t.acc
              : (glass ? Colors.white.withValues(alpha: 0.1) : t.div),
        ),
        boxShadow: active
            ? [BoxShadow(color: t.glow, blurRadius: glowBlur, spreadRadius: 0)]
            : null,
      ),
      child: child,
    );

    if (!glass) return decoratedChild;

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: decoratedChild,
      ),
    );
  }
}

/// Reads the active [AppTokens] from the ambient [Theme], falling back to a
/// dark theme built from [ColorScheme.primary] if none was installed (e.g. a
/// widget test that pumps a bare [MaterialApp] without [AppTheme.build]) --
/// so these widgets degrade gracefully instead of throwing.
AppTokens appTokensOf(BuildContext context) =>
    Theme.of(context).extension<AppTokensExtension>()?.tokens ??
    buildTheme(Theme.of(context).colorScheme.primary, true);

/// Exposes [AppTokens] via the standard [Theme.of] lookup so widgets deep in
/// the tree (that don't want to reach for Provider directly) can read the
/// full derived palette, not just the handful of slots [ColorScheme] has
/// room for.
class AppTokensExtension extends ThemeExtension<AppTokensExtension> {
  final AppTokens tokens;
  const AppTokensExtension(this.tokens);

  @override
  AppTokensExtension copyWith({AppTokens? tokens}) =>
      AppTokensExtension(tokens ?? this.tokens);

  @override
  ThemeExtension<AppTokensExtension> lerp(
    covariant ThemeExtension<AppTokensExtension>? other,
    double t,
  ) => this;
}
