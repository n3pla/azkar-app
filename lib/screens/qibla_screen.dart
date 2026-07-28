import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../l10n/gen/app_localizations.dart';
import '../services/location_service.dart';
import '../services/qibla_calculator.dart';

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
    final position = await LocationService().getCurrentPosition();
    return qiblaBearing(
      latitude: position.latitude,
      longitude: position.longitude,
    );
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

  const _LocationErrorState({required this.error, required this.onRetry});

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
  StreamSubscription<CompassEvent>? _subscription;
  double? _heading;
  bool _compassSupported = true;

  @override
  void initState() {
    super.initState();
    final events = FlutterCompass.events;
    if (events == null) {
      _compassSupported = false;
    } else {
      _subscription = events.listen((event) {
        if (event.heading != null) {
          setState(() => _heading = event.heading);
        }
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bearingText = l10n.qiblaBearingLabel(
      widget.qiblaBearingDegrees.round(),
    );

    if (!_compassSupported || _heading == null) {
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
              if (!_compassSupported) ...[
                Text(l10n.qiblaCompassUnavailable, textAlign: TextAlign.center),
                const SizedBox(height: 12),
              ] else
                const CircularProgressIndicator(),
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
          Transform.rotate(
            angle: rotation,
            child: Icon(
              Icons.navigation,
              size: 140,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(bearingText, style: Theme.of(context).textTheme.headlineSmall),
        ],
      ),
    );
  }
}
