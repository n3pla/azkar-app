import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/prayer_settings_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/location_service.dart';
import '../services/prayer_time_service.dart';
import '../utils/prayer_method_names.dart';
import '../widgets/glow_card.dart';
import '../widgets/live_sky_background.dart';
import 'manual_location_screen.dart';

String _prayerLabel(AppLocalizations l10n, String key) => switch (key) {
  'fajr' => l10n.prayerFajr,
  'sunrise' => l10n.prayerSunrise,
  'dhuhr' => l10n.prayerDhuhr,
  'asr' => l10n.prayerAsr,
  'maghrib' => l10n.prayerMaghrib,
  'isha' => l10n.prayerIsha,
  _ => key,
};

/// Full-day prayer timeline -- new in the design handoff (previously only
/// shown as a single "next prayer" line on Home).
class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  late Future<DailyPrayerTimes> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<DailyPrayerTimes> _load() async {
    final settings = context.read<PrayerSettingsController>();
    final position = await LocationService().getPositionOrManual(
      manualLatitude: settings.manualLatitude,
      manualLongitude: settings.manualLongitude,
    );
    return PrayerTimeService().calculateAsync(
      latitude: position.latitude,
      longitude: position.longitude,
      date: DateTime.now(),
      method: settings.method,
      source: settings.source,
      madhab: settings.madhab,
    );
  }

  Future<void> _openManualLocation() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ManualLocationScreen()),
    );
    if (saved == true && mounted) setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = appTokensOf(context);
    final method = context.watch<PrayerSettingsController>().method;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(l10n.navPrayerTimes),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          FutureBuilder<DailyPrayerTimes>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.locationGenericErrorMessage, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => setState(() => _future = _load()),
                      child: Text(l10n.retryLabel),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _openManualLocation,
                      child: Text(l10n.enterLocationManuallyButton),
                    ),
                  ],
                ),
              ),
            );
          }

          final times = snapshot.data!;
          final now = DateTime.now();
          final next = times.nextAfter(now);
          final entries = times.ordered.where((e) => e.key != 'sunrise').toList();
          final dayStart = times.fajr;
          final dayEnd = times.isha;
          final dayLen = dayEnd.difference(dayStart).inMinutes;
          final nowFraction = dayLen > 0
              ? (now.difference(dayStart).inMinutes / dayLen).clamp(0.0, 1.0)
              : 0.0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Stack(
                children: [
                  Positioned(
                    left: 26,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 1, color: t.div),
                  ),
                  Positioned(
                    left: 26,
                    top: 0,
                    child: FractionallySizedBox(
                      heightFactor: nowFraction,
                      child: Container(
                        width: 1,
                        decoration: BoxDecoration(
                          color: t.acc,
                          boxShadow: [BoxShadow(color: t.glow, blurRadius: 8)],
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: entries.map((entry) {
                      final isNext = next?.key == entry.key;
                      final isPast = entry.value.isBefore(now);
                      final state = isNext
                          ? l10n.nextLabel
                          : isPast
                          ? l10n.passedLabel
                          : l10n.upcomingLabel;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 52,
                              child: Center(
                                child: Container(
                                  width: isNext ? 9 : 7,
                                  height: isNext ? 9 : 7,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isNext ? t.acc : t.div,
                                    boxShadow: isNext
                                        ? [BoxShadow(color: t.glow, blurRadius: 12)]
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Opacity(
                                opacity: isPast && !isNext ? 0.5 : 1,
                                child: GlowCard(
                                  glass: true,
                                  active: isNext,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 14,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _prayerLabel(l10n, entry.key),
                                          style: TextStyle(fontSize: 13, color: t.text),
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            TimeOfDay.fromDateTime(entry.value).format(context),
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: isNext ? t.acc : t.text,
                                            ),
                                          ),
                                          Text(
                                            state,
                                            style: TextStyle(fontSize: 9.5, color: t.muted),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.access_time, size: 14, color: t.muted),
                  const SizedBox(width: 6),
                  Text(
                    prayerMethodName(method),
                    style: TextStyle(fontSize: 11.5, color: t.muted),
                  ),
                ],
              ),
            ],
          );
        },
          ),
        ],
      ),
    );
  }
}
