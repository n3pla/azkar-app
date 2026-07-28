import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../controllers/prayer_settings_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../screens/manual_location_screen.dart';
import '../services/location_service.dart';
import '../services/prayer_time_service.dart';

class PrayerTimesCard extends StatefulWidget {
  const PrayerTimesCard({super.key});

  @override
  State<PrayerTimesCard> createState() => _PrayerTimesCardState();
}

class _PrayerTimesCardState extends State<PrayerTimesCard> {
  late Future<Position> _positionFuture;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _positionFuture = _loadPosition();
    // Recomputes the "next prayer" countdown text periodically; cheap local
    // arithmetic, no new location fetch or network call.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<Position> _loadPosition() {
    final settings = context.read<PrayerSettingsController>();
    return LocationService().getPositionOrManual(
      manualLatitude: settings.manualLatitude,
      manualLongitude: settings.manualLongitude,
    );
  }

  Future<void> _openManualLocation() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ManualLocationScreen()),
    );
    if (saved == true && mounted) {
      setState(() {
        _positionFuture = _loadPosition();
      });
    }
  }

  String _prayerLabel(AppLocalizations l10n, String key) => switch (key) {
    'fajr' => l10n.prayerFajr,
    'sunrise' => l10n.prayerSunrise,
    'dhuhr' => l10n.prayerDhuhr,
    'asr' => l10n.prayerAsr,
    'maghrib' => l10n.prayerMaghrib,
    'isha' => l10n.prayerIsha,
    _ => key,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final method = context.watch<PrayerSettingsController>().method;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<Position>(
          future: _positionFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 24,
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            }
            if (snapshot.hasError) {
              final message = switch (snapshot.error) {
                LocationServiceDisabledException() =>
                  l10n.locationServiceDisabledMessage,
                PermissionDeniedException() =>
                  l10n.locationPermissionDeniedMessage,
                _ => l10n.locationGenericErrorMessage,
              };
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => setState(() {
                          _positionFuture = _loadPosition();
                        }),
                        child: Text(l10n.retryLabel),
                      ),
                      TextButton(
                        onPressed: _openManualLocation,
                        child: Text(l10n.enterLocationManuallyButton),
                      ),
                    ],
                  ),
                ],
              );
            }

            final position = snapshot.data!;
            final service = PrayerTimeService();
            final now = DateTime.now();
            final todayTimes = service.calculate(
              latitude: position.latitude,
              longitude: position.longitude,
              date: now,
              method: method,
            );

            var next = todayTimes.nextAfter(now);
            if (next == null) {
              final tomorrowTimes = service.calculate(
                latitude: position.latitude,
                longitude: position.longitude,
                date: now.add(const Duration(days: 1)),
                method: method,
              );
              next = MapEntry('fajr', tomorrowTimes.fajr);
            }

            final prayerLabel = _prayerLabel(l10n, next.key);
            final timeLabel = TimeOfDay.fromDateTime(next.value).format(context);

            return Row(
              children: [
                Icon(
                  Icons.access_time,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.prayerNextLabel(prayerLabel, timeLabel),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
