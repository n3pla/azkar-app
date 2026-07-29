import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:provider/provider.dart';

import '../controllers/prayer_settings_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/compass/web_compass.dart';
import '../services/location_service.dart';
import '../services/qibla_calculator.dart';
import 'manual_location_screen.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  late Future<double> _bearingFuture;

  @override
  void initState() {
    super.initState();
    _bearingFuture = _loadBearing();
  }

  Future<double> _loadBearing() async {
    final settings = context.read<PrayerSettingsController>();
    final position = await LocationService().getPositionOrManual(
      manualLatitude: settings.manualLatitude,
      manualLongitude: settings.manualLongitude,
    );
    return qiblaBearing(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  Future<void> _openManualLocation() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ManualLocationScreen()),
    );
    if (saved == true && mounted) {
      setState(() {
        _bearingFuture = _loadBearing();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.qiblaTitle)),
      body: FutureBuilder<double>(
        future: _bearingFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _LocationErrorState(
              error: snapshot.error,
              onRetry: () => setState(() {
                _bearingFuture = _loadBearing();
              }),
              onEnterManually: _openManualLocation,
            );
          }
          return _CompassView(qiblaBearingDegrees: snapshot.data!);
        },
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
  final double qiblaBearingDegrees;

  const _CompassView({required this.qiblaBearingDegrees});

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

  @override
  void initState() {
    super.initState();
    final events = FlutterCompass.events;
    if (events != null) {
      _nativeSubscription = events.listen((event) {
        if (event.heading != null) {
          setState(() => _heading = event.heading);
        }
      });
    } else {
      // flutter_compass has no web implementation at all -- try the
      // browser's own DeviceOrientationEvent API instead.
      _nativeAvailable = false;
      _webCompass = WebCompass();
    }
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
        if (mounted) setState(() => _heading = heading);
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
    final bearingText = l10n.qiblaBearingLabel(
      widget.qiblaBearingDegrees.round(),
    );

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
              Icon(
                Icons.explore_outlined,
                size: 96,
                color: Theme.of(context).colorScheme.primary,
              ),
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
                bearingText,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
      );
    }

    final rotation = (widget.qiblaBearingDegrees - _heading!) * (math.pi / 180);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RepaintBoundary(
            child: Transform.rotate(
              angle: rotation,
              child: Icon(
                Icons.navigation,
                size: 140,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(bearingText, style: Theme.of(context).textTheme.headlineSmall),
        ],
      ),
    );
  }
}
