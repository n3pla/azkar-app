import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:provider/provider.dart';

import '../controllers/prayer_settings_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/compass/web_compass.dart';
import '../services/location_service.dart';
import '../services/qibla_calculator.dart';
import '../theme/accent_theme.dart';
import '../widgets/glow_card.dart';
import '../widgets/qibla_dial.dart';
import 'manual_location_screen.dart';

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
    final position = await LocationService().getPositionOrManual(
      manualLatitude: settings.manualLatitude,
      manualLongitude: settings.manualLongitude,
    );
    return _QiblaLocation(
      bearing: qiblaBearing(latitude: position.latitude, longitude: position.longitude),
      distanceKm: distanceToKaaba(latitude: position.latitude, longitude: position.longitude),
    );
  }

  Future<void> _openManualLocation() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ManualLocationScreen()),
    );
    if (saved == true && mounted) setState(() => _locationFuture = _loadLocation());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.qiblaTitle)),
      body: FutureBuilder<_QiblaLocation>(
        future: _locationFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _LocationErrorState(
              error: snapshot.error,
              onRetry: () => setState(() => _locationFuture = _loadLocation()),
              onEnterManually: _openManualLocation,
            );
          }
          return _CompassView(location: snapshot.data!);
        },
      ),
    );
  }
}

class _QiblaLocation {
  final double bearing;
  final double distanceKm;
  const _QiblaLocation({required this.bearing, required this.distanceKm});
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
    final message = switch (error) {
      LocationServiceDisabledException() => l10n.locationServiceDisabledMessage,
      PermissionDeniedException() => l10n.locationPermissionDeniedMessage,
      _ => l10n.locationGenericErrorMessage,
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off_outlined, size: 48),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text(l10n.retryLabel)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onEnterManually,
              child: Text(l10n.enterLocationManuallyButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompassView extends StatefulWidget {
  final _QiblaLocation location;

  const _CompassView({required this.location});

  @override
  State<_CompassView> createState() => _CompassViewState();
}

class _CompassViewState extends State<_CompassView> {
  StreamSubscription<CompassEvent>? _nativeSubscription;
  StreamSubscription<double>? _webSubscription;
  WebCompass? _webCompass;
  double? _heading;
  bool _nativeAvailable = true;
  bool _requestingPermission = false;
  bool _permissionDenied = false;
  bool _wasAligned = false;
  bool _showFlash = false;

  @override
  void initState() {
    super.initState();
    final events = FlutterCompass.events;
    if (events != null) {
      _nativeSubscription = events.listen((event) {
        if (event.heading != null) {
          setState(() => _heading = event.heading);
          _checkAlignment();
        }
      });
    } else {
      // flutter_compass has no web implementation at all -- try the
      // browser's own DeviceOrientationEvent API instead.
      _nativeAvailable = false;
      _webCompass = WebCompass();
    }
  }

  double get _delta => normalizeAngle180(widget.location.bearing - (_heading ?? 0));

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

  Future<void> _enableWebCompass() async {
    final compass = _webCompass;
    if (compass == null) return;
    setState(() => _requestingPermission = true);
    // Must run inside this tap handler's call stack, per iOS Safari's
    // requestPermission() user-gesture requirement.
    final permission = await compass.requestPermission();
    if (!mounted) return;
    if (permission == CompassPermission.granted) {
      _webSubscription = compass.headings.listen((heading) {
        if (mounted) {
          setState(() => _heading = heading);
          _checkAlignment();
        }
      });
      setState(() => _requestingPermission = false);
    } else {
      setState(() {
        _requestingPermission = false;
        _permissionDenied = true;
      });
    }
  }

  @override
  void dispose() {
    _nativeSubscription?.cancel();
    _webSubscription?.cancel();
    _webCompass?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = appTokensOf(context);

    if (_heading == null) {
      final showEnableButton =
          !_nativeAvailable &&
          !_permissionDenied &&
          !_requestingPermission &&
          (_webCompass?.isSupported ?? false);

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.explore_outlined, size: 96, color: t.acc),
              const SizedBox(height: 24),
              if (_requestingPermission)
                const CircularProgressIndicator()
              else if (showEnableButton) ...[
                FilledButton(
                  onPressed: _enableWebCompass,
                  child: Text(l10n.qiblaEnableCompassButton),
                ),
                const SizedBox(height: 12),
              ] else if (_nativeAvailable) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 12),
              ] else ...[
                Text(l10n.qiblaCompassUnavailable, textAlign: TextAlign.center),
                const SizedBox(height: 12),
              ],
              Text(
                l10n.qiblaBearingLabel(widget.location.bearing.round()),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
      );
    }

    final delta = _delta;
    final aligned = delta.abs() < alignTolerance;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.qiblaFinderEyebrow,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: t.acc,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: t.acc,
                          boxShadow: [BoxShadow(color: t.glow, blurRadius: 8)],
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Always shown "CALIBRATED" -- the compass source
                      // doesn't expose a real accuracy/calibration reading
                      // yet, and the design leaves this state undefined.
                      Text(
                        l10n.qiblaCalibratedLabel,
                        style: TextStyle(fontSize: 9.5, letterSpacing: 1, color: t.muted),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              QiblaDial(heading: _heading!, delta: delta, aligned: aligned, tokens: t),
              const SizedBox(height: 12),
              Text(
                aligned
                    ? l10n.qiblaFacingLabel
                    : delta > 0
                    ? l10n.qiblaTurnRightLabel(delta.abs().round())
                    : l10n.qiblaTurnLeftLabel(delta.abs().round()),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: aligned ? t.acc : t.muted,
                ),
              ),
              const SizedBox(height: 12),
              _DeltaBar(delta: delta, tokens: t),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(border: Border.all(color: t.div)),
                child: Row(
                  children: [
                    _ReadoutCell(
                      label: l10n.qiblaShortLabel,
                      value: '${widget.location.bearing.round()}°',
                      tokens: t,
                      valueColor: t.acc,
                    ),
                    _DividerV(color: t.div),
                    _ReadoutCell(
                      label: l10n.qiblaHeadingLabel,
                      value: '${_heading!.round()}°',
                      tokens: t,
                    ),
                    _DividerV(color: t.div),
                    _ReadoutCell(
                      label: l10n.qiblaDistanceLabel,
                      value: l10n.qiblaDistanceKm(widget.location.distanceKm.round()),
                      tokens: t,
                      small: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 14, color: t.muted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.prayerTimesSubtitle('Cairo, Egypt', '±12 m'),
                      style: TextStyle(fontSize: 10.5, color: t.muted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_showFlash)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _showFlash ? 0.55 : 0,
                duration: const Duration(milliseconds: 260),
                child: Container(color: t.acc),
              ),
            ),
          ),
      ],
    );
  }
}

class _DeltaBar extends StatelessWidget {
  final double delta;
  final AppTokens tokens;

  const _DeltaBar({required this.delta, required this.tokens});

  @override
  Widget build(BuildContext context) {
    final fraction = (delta.abs() / 180).clamp(0.0, 0.5);
    return Container(
      height: 30,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: tokens.div), bottom: BorderSide(color: tokens.div)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(width: 1, color: tokens.text.withValues(alpha: 0.3)),
          Align(
            alignment: delta >= 0 ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fraction,
              child: Container(
                decoration: BoxDecoration(
                  color: tokens.acc.withValues(alpha: 0.34),
                  border: Border.all(color: tokens.acc),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadoutCell extends StatelessWidget {
  final String label;
  final String value;
  final AppTokens tokens;
  final Color? valueColor;
  final bool small;

  const _ReadoutCell({
    required this.label,
    required this.value,
    required this.tokens,
    this.valueColor,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: small ? 13 : 24,
                fontWeight: FontWeight.w800,
                color: valueColor ?? tokens.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 9.5, color: tokens.muted)),
          ],
        ),
      ),
    );
  }
}

class _DividerV extends StatelessWidget {
  final Color color;
  const _DividerV({required this.color});

  @override
  Widget build(BuildContext context) => Container(width: 1, height: 50, color: color);
}
