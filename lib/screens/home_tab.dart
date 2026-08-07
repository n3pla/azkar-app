import 'package:flutter/material.dart';
// intl also exports a TextDirection; hide it so the dart:ui one (with .rtl)
// stays in scope for Arabic text.
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controllers/prayer_settings_controller.dart';
import '../controllers/theme_controller.dart';
import '../data/azkar_repository.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../services/hijri_calendar.dart';
import '../services/location_service.dart';
import '../services/prayer_time_service.dart';
import '../services/qibla_calculator.dart';
import '../theme/badr.dart';
import '../theme/fonts.dart';
import '../widgets/badr_icons.dart';
import '../widgets/prayer_sun_arc.dart';
import 'azkar_list_screen.dart';
import 'prayer_times_screen.dart';
import 'zakat_screen.dart';
import 'qibla_screen.dart';
import 'tasbih_screen.dart';

/// The Badr Lite home screen: date header, the day arc, the countdown to the
/// next prayer, today's five prayers, the Qibla/Tasbih tiles and the azkar
/// prompt -- all type and glass over the live sky, no app bar.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final Future<List<AzkarCategory>> _categoriesFuture;
  late Future<_PrayerData?> _prayerFuture;
  late Future<String?> _placeNameFuture;
  int _tasbihCount = 0;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = context.read<AzkarRepository>().loadCategories();
    _prayerFuture = _loadPrayerData();
    _placeNameFuture = _loadPlaceName();
    _loadTasbihCount();
  }

  Future<void> _loadTasbihCount() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _tasbihCount = prefs.getInt('tasbih_count') ?? 0);
  }

  Future<String?> _loadPlaceName() async {
    try {
      final settings = context.read<PrayerSettingsController>();
      final position = await LocationService().getPositionOrManual(
        manualLatitude: settings.manualLatitude,
        manualLongitude: settings.manualLongitude,
      );
      return LocationService().resolvePlaceName(
        position.latitude,
        position.longitude,
      );
    } catch (_) {
      return null;
    }
  }

  Future<_PrayerData?> _loadPrayerData() async {
    try {
      final settings = context.read<PrayerSettingsController>();
      final position = await LocationService().getPositionOrManual(
        manualLatitude: settings.manualLatitude,
        manualLongitude: settings.manualLongitude,
      );
      final service = PrayerTimeService();
      final now = DateTime.now();
      final todayTimes = await service.calculateAsync(
        latitude: position.latitude,
        longitude: position.longitude,
        date: now,
        method: settings.method,
        source: settings.source,
        madhab: settings.madhab,
      );
      // Fetched unconditionally, not just when today has already run out:
      // the screen now answers "next prayer" against the live clock, so it
      // needs the fallback ready before Isha passes, not after.
      final tomorrow = await service.calculateAsync(
        latitude: position.latitude,
        longitude: position.longitude,
        date: now.add(const Duration(days: 1)),
        method: settings.method,
        source: settings.source,
        madhab: settings.madhab,
      );
      return _PrayerData(
        today: todayTimes,
        tomorrowFajr: MapEntry('fajr', tomorrow.fajr),
        loadedAt: now,
        bearing: qiblaBearing(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
        distanceKm: distanceToKaaba(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Watching the controller rebuilds this screen once a minute, which is
    // what makes the arc marker and the countdown advance while the app sits
    // open -- no timer of its own, and no reload of the prayer data.
    final theme = context.watch<ThemeController>();
    final accent = theme.sky.accent;
    final now = theme.now;

    return FutureBuilder<_PrayerData?>(
      future: _prayerFuture,
      builder: (context, prayerSnapshot) {
        final data = prayerSnapshot.data;

        return ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 26, 26, 0),
              child: FutureBuilder<String?>(
                future: _placeNameFuture,
                builder: (context, place) =>
                    _Header(l10n: l10n, placeName: place.data),
              ),
            ),
            if (data == null)
              SizedBox(
                height: 260,
                child: Center(
                  child: prayerSnapshot.connectionState == ConnectionState.done
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 26),
                          child: Text(
                            l10n.locationGenericErrorMessage,
                            textAlign: TextAlign.center,
                            style: Badr.sub(size: 12),
                          ),
                        )
                      : const CircularProgressIndicator(),
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: PrayerSunArc(
                  times: data.today,
                  now: now,
                  accent: accent,
                  labelFor: (key) => _prayerLabel(l10n, key),
                ),
              ),
              _Countdown(l10n: l10n, data: data, now: now, accent: accent),
              // No rule above Fajr -- only the dividers between prayer rows.
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 14, 26, 0),
                child: _PrayerList(
                  l10n: l10n,
                  data: data,
                  now: now,
                  accent: accent,
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              // Two equal halves, matching the prototype's
              // `grid-template-columns: 1fr 1fr`. IntrinsicHeight makes the
              // glass panels match height as well as width.
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _Tile(
                        icon: QiblaIcon(color: accent),
                        title: l10n.qiblaShortLabel,
                        meta: data == null
                            ? l10n.qiblaEntrySubtitle
                            : '${data.bearing.round()}° · '
                                  '${l10n.qiblaDistanceKm(data.distanceKm.round())}',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const QiblaScreen(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Tile(
                        icon: TasbihIcon(color: accent),
                        title: l10n.tasbihShortLabel,
                        meta: l10n.tasbihTodayLabel(_tasbihCount),
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const TasbihScreen(),
                            ),
                          );
                          _loadTasbihCount();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: _Tile(
                icon: Icon(Icons.savings_outlined, size: 20, color: accent),
                title: l10n.zakatTitle,
                meta: l10n.zakatEntrySubtitle,
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const ZakatScreen())),
              ),
            ),
            FutureBuilder<List<AzkarCategory>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                final categories = snapshot.data;
                if (categories == null || categories.isEmpty) {
                  return const SizedBox(height: 22);
                }
                // Morning azkar until early afternoon, evening after -- the
                // prototype flips at its own sky's evening keyframe.
                final evening =
                    DateTime.now().hour >= 17 || DateTime.now().hour < 4;
                final category = categories.firstWhere(
                  (c) => c.id == (evening ? 'evening' : 'morning'),
                  orElse: () => categories.first,
                );
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                  child: _AzkarPrompt(
                    l10n: l10n,
                    accent: accent,
                    category: category,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _PrayerData {
  final DailyPrayerTimes today;

  /// Tomorrow's Fajr, so the "next prayer" answer survives the stretch between
  /// tonight's Isha and midnight without another solver round trip.
  final MapEntry<String, DateTime> tomorrowFajr;
  final DateTime loadedAt;
  final double bearing;
  final double distanceKm;

  const _PrayerData({
    required this.today,
    required this.tomorrowFajr,
    required this.loadedAt,
    required this.bearing,
    required this.distanceKm,
  });

  /// The next prayer as of [now].
  ///
  /// Deliberately a function of the live clock rather than a field frozen at
  /// load: the home screen rebuilds every minute off [ThemeController], and a
  /// stored value would keep counting down to a prayer that has already been
  /// called.
  ///
  /// ponytail: still only covers today. Once [now] rolls past midnight,
  /// [today] itself is yesterday's schedule and the whole thing needs
  /// reloading -- as it did before this change, since reopening the app was
  /// the only way to refresh it at all.
  MapEntry<String, DateTime> nextAfter(DateTime now) =>
      today.nextAfter(now) ?? tomorrowFajr;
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

/// Weekday + date over the Hijri date, with the city right-aligned.
class _Header extends StatelessWidget {
  final AppLocalizations l10n;
  final String? placeName;

  const _Header({required this.l10n, this.placeName});

  @override
  Widget build(BuildContext context) {
    final langCode = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    // Local tabular arithmetic plus whatever day correction was last synced
    // (zero until one has been). Never waits on the network.
    final hijri = HijriCalendarSync.dateFor(now);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat.MMMMEEEEd(langCode).format(now).toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.96,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.hijriDateLabel(
                  hijri.day,
                  hijriMonthName(hijri.month, langCode),
                  hijri.year,
                ),
                style: TextStyle(
                  fontSize: 11,
                  height: 1.2,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 0.55,
                  color: Colors.white.withValues(alpha: 0.32),
                ),
              ),
            ],
          ),
        ),
        if (placeName != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 2),
            child: Text(
              placeName!,
              style: TextStyle(
                fontSize: 11,
                height: 1.2,
                fontWeight: FontWeight.w300,
                color: Colors.white.withValues(alpha: 0.32),
              ),
            ),
          ),
      ],
    );
  }
}

/// "{current prayer} · {time}" over the hero numerals over "until {next}".
class _Countdown extends StatelessWidget {
  final AppLocalizations l10n;
  final _PrayerData data;
  final DateTime now;
  final Color accent;

  const _Countdown({
    required this.l10n,
    required this.data,
    required this.now,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final long = context.watch<PrayerSettingsController>().countdownLong;
    final next = data.nextAfter(now);
    final current = _currentPrayer();
    final diff = next.value.difference(now);
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;

    final parts = <({int n, String unit})>[
      if (hours > 0)
        (n: hours, unit: long ? l10n.unitHourLong(hours) : l10n.unitHourShort),
      (
        n: minutes,
        unit: long ? l10n.unitMinuteLong(minutes) : l10n.unitMinuteShort,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 2),
      child: Column(
        children: [
          Text(
            '${_prayerLabel(l10n, current.key)} · '
            '${TimeOfDay.fromDateTime(current.value).format(context)}',
            style: Badr.eyebrow(
              size: 11,
              tracking: 0.14,
            ).copyWith(color: Colors.white.withValues(alpha: 0.42)),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              for (final part in parts) ...[
                if (part != parts.first) SizedBox(width: long ? 9 : 7),
                Text(
                  '${part.n}',
                  // `200 54px/1, letter-spacing: -.04em` in the design. w200
                  // resolves for real now that Inter's ExtraLight is bundled;
                  // it used to fall back to Regular and come out hard-edged
                  // instead of hairline.
                  style: TextStyle(
                    fontSize: 54,
                    height: 1,
                    fontWeight: FontWeight.w200,
                    letterSpacing: -2.2,
                    color: Colors.white,
                    shadows: const [
                      Shadow(
                        color: Color(0x73000000),
                        blurRadius: 20,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  part.unit,
                  // `400 17px/1, letter-spacing: -.01em`.
                  style: TextStyle(
                    fontSize: 17,
                    height: 1,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.17,
                    color: Colors.white.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 3),
          Text(
            l10n.untilPrayerLabel(_prayerLabel(l10n, next.key)),
            textAlign: TextAlign.center,
            style: Badr.eyebrow(
              size: 11,
              tracking: 0.14,
            ).copyWith(color: accent),
          ),
        ],
      ),
    );
  }

  /// The prayer whose window we are currently in.
  MapEntry<String, DateTime> _currentPrayer() {
    final prayers = data.today.ordered
        .where((e) => e.key != 'sunrise')
        .toList();
    var current = prayers.first;
    for (final entry in prayers) {
      if (!entry.value.isAfter(now)) current = entry;
    }
    return current;
  }
}

/// The five prayer rows: dot, name, "NOW" tag, time -- hairline between.
class _PrayerList extends StatelessWidget {
  final AppLocalizations l10n;
  final _PrayerData data;
  final DateTime now;
  final Color accent;

  const _PrayerList({
    required this.l10n,
    required this.data,
    required this.now,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final prayers = data.today.ordered
        .where((e) => e.key != 'sunrise')
        .toList();
    var activeIndex = 0;
    for (var i = 0; i < prayers.length; i++) {
      if (!prayers[i].value.isAfter(now)) activeIndex = i;
    }

    return GestureDetector(
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const PrayerTimesScreen())),
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          for (var i = 0; i < prayers.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: i < prayers.length - 1
                    ? Border(bottom: BorderSide(color: Badr.hairline))
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == activeIndex
                          ? accent
                          : Colors.white.withValues(
                              alpha: i < activeIndex ? 0.15 : 0.09,
                            ),
                      boxShadow: i == activeIndex
                          ? [BoxShadow(color: accent, blurRadius: 9)]
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _prayerLabel(l10n, prayers[i].key),
                      // Only the current prayer is set in 600; the rest sit at
                      // 300 so the row you actually need stands alone. Every
                      // row being 600 at near-full opacity is what made this
                      // list read as a wall of bold next to the design.
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: i == activeIndex
                            ? FontWeight.w600
                            : FontWeight.w300,
                        color: i == activeIndex
                            ? Colors.white
                            : Colors.white.withValues(
                                alpha: i < activeIndex ? 0.3 : 0.72,
                              ),
                      ),
                    ),
                  ),
                  if (i == activeIndex)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: Text(
                        l10n.nowLabel.toUpperCase(),
                        style: Badr.eyebrow(size: 9).copyWith(color: accent),
                      ),
                    ),
                  Text(
                    TimeOfDay.fromDateTime(prayers[i].value).format(context),
                    style: TextStyle(
                      fontSize: 13,
                      height: 1,
                      fontWeight: FontWeight.w500,
                      color: i == activeIndex
                          ? Colors.white
                          : Colors.white.withValues(
                              alpha: i < activeIndex ? 0.22 : 0.52,
                            ),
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

/// One of the two glass tiles under the prayer list.
class _Tile extends StatelessWidget {
  final Widget icon;
  final String title;
  final String meta;
  final VoidCallback onTap;

  const _Tile({
    required this.icon,
    required this.title,
    required this.meta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BadrGlass(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        // Under IntrinsicHeight both tiles get the taller one's height; without
        // this the shorter tile's glass would stop at its own content.
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          icon,
          const SizedBox(height: 8),
          Text(title, style: Badr.label()),
          const SizedBox(height: 2),
          Text(
            meta,
            style: Badr.sub(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// The full-width prompt into today's azkar: eyebrow + "Begin ->" + the
/// category's opening line in Arabic.
class _AzkarPrompt extends StatelessWidget {
  final AppLocalizations l10n;
  final Color accent;
  final AzkarCategory category;

  const _AzkarPrompt({
    required this.l10n,
    required this.accent,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final title = category.id == 'evening'
        ? l10n.categoryTitleEvening
        : l10n.categoryTitleMorning;

    return BadrGlass(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => AzkarListScreen(category: category)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${title.toUpperCase()} · '
                  '${l10n.itemsLeftLabel(category.items.length)}',
                  style: Badr.eyebrow(
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${l10n.beginLabel.toUpperCase()} →',
                style: Badr.eyebrow(tracking: 0.1).copyWith(color: accent),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            category.items.first.arabic,
            textAlign: TextAlign.end,
            textDirection: TextDirection.rtl,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: kArabicFontFamily,
              fontSize: 18,
              height: 1.9,
              color: Colors.white.withValues(alpha: 0.86),
            ),
          ),
        ],
      ),
    );
  }
}
