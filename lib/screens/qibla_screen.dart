import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:provider/provider.dart';

import '../controllers/prayer_settings_controller.dart';
import '../controllers/theme_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/location_service.dart';
import '../services/qibla_calculator.dart';
import '../theme/badr.dart';
import '../widgets/live_sky_background.dart';
import '../widgets/qibla_dial.dart';
import 'manual_location_screen.dart';

/// Qibla finder. Owns its own header (no Material AppBar) so the live sky runs
/// edge to edge behind it, same as every other pushed screen in this design.
class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  late Future<_QiblaLocation> _locationFuture;

  @override
  void initState() {
    super.initState();
    _locationFuture = _loadLocation();
  }

  Future<_QiblaLocation> _loadLocation() async {
    final settings = context.read<PrayerSettingsController>();
    final locationService = LocationService();
    // Bounded by LocationService's own timeout -- a platform that never
    // answers used to leave this screen on its spinner forever.
    final position = await locationService.getPositionOrManual(
      manualLatitude: settings.manualLatitude,
      manualLongitude: settings.manualLongitude,
    );
    final placeName = await locationService.resolvePlaceName(
      position.latitude,
      position.longitude,
    );
    return _QiblaLocation(
      bearing: qiblaBearing(
        latitude: position.latitude,
        longitude: position.longitude,
      ),
      distanceKm: distanceToKaaba(
        latitude: position.latitude,
        longitude: position.longitude,
      ),
      placeName: placeName,
      accuracyMeters: position.accuracy,
    );
  }

  Future<void> _openManualLocation() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ManualLocationScreen()),
    );
    if (saved == true && mounted) {
      setState(() => _locationFuture = _loadLocation());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                  child: Row(
                    children: [
                      BadrBackButton(
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          l10n.qiblaTitle.toUpperCase(),
                          style: Badr.eyebrow(size: 11, tracking: 0.14),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: FutureBuilder<_QiblaLocation>(
                    future: _locationFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return _LocatingState(
                          onEnterManually: _openManualLocation,
                        );
                      }
                      if (snapshot.hasError) {
                        return _LocationErrorState(
                          error: snapshot.error,
                          onRetry: () =>
                              setState(() => _locationFuture = _loadLocation()),
                          onEnterManually: _openManualLocation,
                        );
                      }
                      return _CompassView(location: snapshot.data!);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QiblaLocation {
  final double bearing;
  final double distanceKm;
  final String? placeName;
  final double accuracyMeters;
  const _QiblaLocation({
    required this.bearing,
    required this.distanceKm,
    this.placeName,
    this.accuracyMeters = 0,
  });
}

/// Waiting on a fix. Offers the manual-entry escape hatch straight away rather
/// than only after the wait fails -- indoors, the wait is the common case.
class _LocatingState extends StatelessWidget {
  final VoidCallback onEnterManually;

  const _LocatingState({required this.onEnterManually});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.watch<ThemeController>().sky.accent;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2, color: accent),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.qiblaLocatingMessage,
              textAlign: TextAlign.center,
              style: Badr.sub(size: 12.5),
            ),
            const SizedBox(height: 18),
            _GlassButton(
              label: l10n.enterLocationManuallyButton,
              onTap: onEnterManually,
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationErrorState extends StatelessWidget {
  final Object? error;
  final VoidCallback onRetry;
  final VoidCallback onEnterManually;

  const _LocationErrorState({
    required this.error,
    required this.onRetry,
    required this.onEnterManually,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.watch<ThemeController>().sky.accent;
    final message = switch (error) {
      LocationServiceDisabledException() => l10n.locationServiceDisabledMessage,
      PermissionDeniedException() => l10n.locationPermissionDeniedMessage,
      TimeoutException() => l10n.locationTimeoutMessage,
      _ => l10n.locationGenericErrorMessage,
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_off_outlined, size: 40, color: Badr.textTertiary),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Badr.sub(size: 12.5),
            ),
            const SizedBox(height: 18),
            _GlassButton(
              label: l10n.retryLabel,
              accent: accent,
              onTap: onRetry,
            ),
            const SizedBox(height: 9),
            _GlassButton(
              label: l10n.enterLocationManuallyButton,
              onTap: onEnterManually,
            ),
          ],
        ),
      ),
    );
  }
}

/// The design has no filled Material buttons -- every control is glass with an
/// uppercase eyebrow label.
class _GlassButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color? accent;

  const _GlassButton({required this.label, required this.onTap, this.accent});

  @override
  Widget build(BuildContext context) => BadrGlass(
    radius: 15,
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
    onTap: onTap,
    child: Text(
      label.toUpperCase(),
      style: Badr.eyebrow(size: 10.5, tracking: 0.14).copyWith(
        color: accent ?? Badr.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _CompassView extends StatefulWidget {
  final _QiblaLocation location;

  const _CompassView({required this.location});

  @override
  State<_CompassView> createState() => _CompassViewState();
}

class _CompassViewState extends State<_CompassView> {
  StreamSubscription<CompassEvent>? _subscription;
  double? _heading;
  bool _sensorAvailable = true;
  bool _wasAligned = false;
  bool _showFlash = false;

  @override
  void initState() {
    super.initState();
    final events = FlutterCompass.events;
    if (events == null) {
      // No magnetometer (some tablets, most emulators): the bearing readout
      // still works, the live needle does not.
      _sensorAvailable = false;
    } else {
      _subscription = events.listen((event) {
        if (event.heading != null) _updateHeading(event.heading!);
      });
    }
  }

  double get _delta =>
      normalizeAngle180(widget.location.bearing - (_heading ?? 0));

  /// Sensor events can fire tens of times/sec with sub-degree jitter --
  /// rebuilding the whole compass tree (dial repaint included) on every one
  /// of those is the actual jank source. Only rebuild on a change large
  /// enough to matter visually (dial reads in whole degrees).
  void _updateHeading(double heading) {
    if (_heading != null && (heading - _heading!).abs() < 0.5) return;
    setState(() => _heading = heading);
    _checkAlignment();
  }

  void _checkAlignment() {
    final isAligned = _delta.abs() < alignTolerance;
    if (isAligned && !_wasAligned) {
      setState(() => _showFlash = true);
      Future.delayed(const Duration(milliseconds: 520), () {
        if (mounted) setState(() => _showFlash = false);
      });
    }
    _wasAligned = isAligned;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.watch<ThemeController>().sky.accent;

    // No heading yet: show the computed bearing (which needs no sensor) rather
    // than a spinner that may never resolve.
    if (_heading == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.explore_outlined, size: 64, color: accent),
              const SizedBox(height: 20),
              Text(
                '${widget.location.bearing.round()}°',
                style: const TextStyle(
                  fontSize: 42,
                  height: 1,
                  fontWeight: FontWeight.w200,
                  letterSpacing: -1,
                  color: Badr.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.qiblaShortLabel.toUpperCase(),
                style: Badr.eyebrow(tracking: 0.16),
              ),
              const SizedBox(height: 18),
              Text(
                _sensorAvailable
                    ? l10n.qiblaWaitingForCompass
                    : l10n.qiblaCompassUnavailable,
                textAlign: TextAlign.center,
                style: Badr.sub(size: 12),
              ),
            ],
          ),
        ),
      );
    }

    final delta = _delta;
    final aligned = delta.abs() < alignTolerance;

    // No cards, no panels: the dial takes the screen and the readouts are
    // plain type under it. A compass is an instrument, not a dashboard.
    return Stack(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 2, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.qiblaFinderEyebrow.toUpperCase(),
                    style: Badr.eyebrow(tracking: 0.18).copyWith(color: accent),
                  ),
                  Text(
                    l10n.qiblaCalibratedLabel.toUpperCase(),
                    style: Badr.eyebrow(size: 9.5, tracking: 0.14),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    QiblaDial(
                      heading: _heading!,
                      delta: delta,
                      aligned: aligned,
                      accent: accent,
                    ),
                    // The bearing sits inside the ring: it is the one number
                    // the screen exists to show, and the middle of a compass
                    // card is where the eye already is.
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${widget.location.bearing.round()}°',
                          style: TextStyle(
                            fontSize: 46,
                            height: 1,
                            fontWeight: FontWeight.w200,
                            letterSpacing: -2,
                            color: aligned ? accent : Badr.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          l10n.qiblaShortLabel.toUpperCase(),
                          style: Badr.eyebrow(size: 9.5, tracking: 0.2),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 34),
              child: Column(
                children: [
                  Text(
                    aligned
                        ? l10n.qiblaFacingLabel.toUpperCase()
                        : delta > 0
                        ? l10n.qiblaTurnRightLabel(delta.abs().round())
                            .toUpperCase()
                        : l10n.qiblaTurnLeftLabel(delta.abs().round())
                            .toUpperCase(),
                    textAlign: TextAlign.center,
                    style: Badr.eyebrow(size: 11, tracking: 0.16).copyWith(
                      color: aligned ? accent : Badr.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Heading, distance and place on one hairline-separated
                  // line -- the numbers you check once, not the ones you watch.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Meta('${_heading!.round()}°', l10n.qiblaHeadingLabel),
                      const _MetaDot(),
                      _Meta(
                        l10n.qiblaDistanceKm(widget.location.distanceKm.round()),
                        l10n.qiblaDistanceLabel,
                      ),
                      if (widget.location.placeName != null) ...[
                        const _MetaDot(),
                        Flexible(
                          child: _Meta(
                            widget.location.placeName!,
                            '±${widget.location.accuracyMeters.round()} m',
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_showFlash)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _showFlash ? 0.4 : 0,
                duration: const Duration(milliseconds: 260),
                child: Container(color: accent),
              ),
            ),
          ),
      ],
    );
  }
}

/// One value over its label, in the readout row under the dial.
class _Meta extends StatelessWidget {
  final String value;
  final String label;

  const _Meta(this.value, this.label);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Badr.label(size: 13, weight: FontWeight.w300),
      ),
      const SizedBox(height: 4),
      Text(
        label.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Badr.eyebrow(size: 9),
      ),
    ],
  );
}

class _MetaDot extends StatelessWidget {
  const _MetaDot();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: Container(
      width: 3,
      height: 3,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.22),
      ),
    ),
  );
}

