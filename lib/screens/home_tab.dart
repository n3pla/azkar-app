import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controllers/prayer_settings_controller.dart';
import '../controllers/streak_controller.dart';
import '../data/azkar_repository.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../services/hijri_calendar.dart';
import '../services/location_service.dart';
import '../services/prayer_time_service.dart';
import '../theme/accent_theme.dart';
import '../utils/category_titles.dart';
import '../widgets/category_card.dart';
import '../widgets/glow_card.dart';
import '../widgets/mihrab_arches.dart';
import 'azkar_list_screen.dart';
import 'categories_screen.dart';
import 'favorites_screen.dart';
import 'prayer_times_screen.dart';
import 'qibla_screen.dart';
import 'streak_screen.dart';
import 'tasbih_screen.dart';

const _categoryIcons = {
  'morning': Icons.wb_twilight,
  'evening': Icons.nightlight_round,
  'after_prayer': Icons.self_improvement,
  'before_sleep': Icons.bedtime_outlined,
};

const _weekdayLetters = {
  'en': ['S', 'M', 'T', 'W', 'T', 'F', 'S'],
  'ar': ['ح', 'ن', 'ث', 'ر', 'خ', 'ج', 'س'],
  'ru': ['В', 'П', 'В', 'С', 'Ч', 'П', 'С'],
};

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final Future<List<AzkarCategory>> _categoriesFuture;
  late Future<_PrayerData?> _prayerFuture;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = context.read<AzkarRepository>().loadCategories();
    _prayerFuture = _loadPrayerData();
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
      var todayTimes = await service.calculateAsync(
        latitude: position.latitude,
        longitude: position.longitude,
        date: now,
        method: settings.method,
        source: settings.source,
      );
      var next = todayTimes.nextAfter(now);
      if (next == null) {
        final tomorrow = await service.calculateAsync(
          latitude: position.latitude,
          longitude: position.longitude,
          date: now.add(const Duration(days: 1)),
          method: settings.method,
          source: settings.source,
        );
        next = MapEntry('fajr', tomorrow.fajr);
      }
      return _PrayerData(today: todayTimes, next: next, now: now);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = appTokensOf(context);

    return FutureBuilder<List<AzkarCategory>>(
      future: _categoriesFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final categories = snapshot.data!;
        final streak = context.watch<StreakController>();
        final totalCategories = categories.length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
          children: [
            _DateRow(l10n: l10n, tokens: t),
            const SizedBox(height: 16),
            _WeekStrip(streak: streak, totalCategories: totalCategories, tokens: t),
            const SizedBox(height: 16),
            FutureBuilder<_PrayerData?>(
              future: _prayerFuture,
              builder: (context, prayerSnapshot) => _NextPrayerHero(
                l10n: l10n,
                tokens: t,
                data: prayerSnapshot.data,
                loading: prayerSnapshot.connectionState != ConnectionState.done,
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<_PrayerData?>(
              future: _prayerFuture,
              builder: (context, prayerSnapshot) => _PrayerStrip(
                l10n: l10n,
                tokens: t,
                data: prayerSnapshot.data,
              ),
            ),
            const SizedBox(height: 16),
            _StreakRow(
              l10n: l10n,
              tokens: t,
              streak: streak,
              totalCategories: totalCategories,
            ),
            const SizedBox(height: 16),
            _QuickActions(l10n: l10n, tokens: t),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.categoriesTitle,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: t.text,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CategoriesScreen(categories: categories),
                    ),
                  ),
                  child: Text(
                    l10n.seeAllLabel(categories.length),
                    style: TextStyle(fontSize: 12.5, color: t.acc),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: categories
                  .take(2)
                  .map(
                    (category) => CategoryCard(
                      icon: _categoryIcons[category.id] ?? Icons.auto_awesome,
                      title: categoryDisplayTitle(l10n, category.id),
                      subtitle: l10n.azkarCountLabel(category.items.length),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AzkarListScreen(category: category),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        );
      },
    );
  }
}

class _PrayerData {
  final DailyPrayerTimes today;
  final MapEntry<String, DateTime> next;
  final DateTime now;

  const _PrayerData({required this.today, required this.next, required this.now});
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

class _DateRow extends StatelessWidget {
  final AppLocalizations l10n;
  final AppTokens tokens;

  const _DateRow({required this.l10n, required this.tokens});

  @override
  Widget build(BuildContext context) {
    final langCode = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final hijri = hijriFromGregorian(now);
    final monthName = hijriMonthName(hijri.month, langCode);
    final weekdayName = DateFormat.EEEE(langCode).format(now);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              weekdayName,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: tokens.text),
            ),
            Text(
              l10n.hijriDateLabel(hijri.day, monthName, hijri.year),
              style: TextStyle(fontFamily: 'Amiri', fontSize: 13, color: tokens.muted),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(border: Border.all(color: tokens.div)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_on_outlined, size: 14, color: tokens.acc),
              const SizedBox(width: 4),
              Text('Cairo', style: TextStyle(fontSize: 10.5, color: tokens.text)),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeekStrip extends StatelessWidget {
  final StreakController streak;
  final int totalCategories;
  final AppTokens tokens;

  const _WeekStrip({
    required this.streak,
    required this.totalCategories,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    final langCode = Localizations.localeOf(context).languageCode;
    final letters = _weekdayLetters[langCode] ?? _weekdayLetters['en']!;
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday % 7));

    return Row(
      children: List.generate(7, (i) {
        final day = startOfWeek.add(Duration(days: i));
        final isToday = day.year == now.year && day.month == now.month && day.day == now.day;
        final state = streak.stateFor(day, totalCategories: totalCategories);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              children: [
                Text(letters[i], style: TextStyle(fontSize: 9, color: tokens.muted)),
                const SizedBox(height: 4),
                AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isToday ? tokens.acc : null,
                      border: isToday ? null : Border.all(color: tokens.div),
                      boxShadow: isToday
                          ? [BoxShadow(color: tokens.glow, blurRadius: 16)]
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: 10,
                        color: isToday ? tokens.onAcc : tokens.muted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: state == DayCompletion.full
                        ? tokens.acc.withValues(alpha: 0.7)
                        : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _NextPrayerHero extends StatelessWidget {
  final AppLocalizations l10n;
  final AppTokens tokens;
  final _PrayerData? data;
  final bool loading;

  const _NextPrayerHero({
    required this.l10n,
    required this.tokens,
    required this.data,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    // `flex: none`-equivalent: this widget must never be handed unbounded
    // height by a Column/Expanded above it (it isn't here -- it sits directly
    // in a ListView), matching the design handoff's explicit warning that an
    // `overflow: hidden` hero collapses to ~0 height inside a shrinking flex
    // parent.
    return ClipRect(
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: tokens.acc),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  tokens.acc.withValues(alpha: 0.24),
                  tokens.acc.withValues(alpha: 0.05),
                  Colors.transparent,
                ],
              ),
              boxShadow: [BoxShadow(color: tokens.glow, blurRadius: 34)],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(
                        l10n.nextPrayerEyebrow,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: tokens.acc,
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.access_time, size: 14, color: tokens.acc),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (loading)
                    const Center(child: CircularProgressIndicator())
                  else if (data == null)
                    Text(
                      l10n.locationGenericErrorMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: tokens.muted),
                    )
                  else ...[
                    Center(
                      child: Column(
                        children: [
                          Text(
                            _prayerLabel(l10n, data!.next.key),
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 20,
                              color: tokens.acc2,
                            ),
                          ),
                          Text(
                            TimeOfDay.fromDateTime(data!.next.value).format(context),
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.2,
                              color: tokens.text,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _countdownLabel(l10n, data!.next.value, data!.now),
                            style: TextStyle(fontSize: 12.5, color: tokens.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      child: LinearProgressIndicator(
                        value: _dayProgress(data!),
                        minHeight: 5,
                        backgroundColor: tokens.text.withValues(alpha: 0.12),
                        color: tokens.acc,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Positioned(
            top: -110,
            left: 0,
            right: 0,
            child: MihrabArches(color: tokens.acc),
          ),
        ],
      ),
    );
  }

  String _countdownLabel(AppLocalizations l10n, DateTime next, DateTime now) {
    final diff = next.difference(now);
    if (diff.inHours > 0) {
      return l10n.inDurationLabel(diff.inHours, diff.inMinutes % 60);
    }
    return l10n.inMinutesLabel(diff.inMinutes.clamp(0, 59));
  }

  double _dayProgress(_PrayerData data) {
    final start = data.today.fajr;
    final end = data.today.isha;
    final total = end.difference(start).inMinutes;
    if (total <= 0) return 0;
    final elapsed = data.now.difference(start).inMinutes;
    return (elapsed / total).clamp(0, 1);
  }
}

class _PrayerStrip extends StatelessWidget {
  final AppLocalizations l10n;
  final AppTokens tokens;
  final _PrayerData? data;

  const _PrayerStrip({required this.l10n, required this.tokens, required this.data});

  @override
  Widget build(BuildContext context) {
    final entries = data?.today.ordered
            .where((e) => e.key != 'sunrise')
            .toList() ??
        const <MapEntry<String, DateTime>>[];

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PrayerTimesScreen()),
      ),
      child: GlowCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.navPrayerTimes,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: tokens.muted),
                ),
                Text(l10n.openLabel, style: TextStyle(fontSize: 11, color: tokens.acc)),
              ],
            ),
            const SizedBox(height: 10),
            if (entries.isEmpty)
              Text('—', style: TextStyle(color: tokens.muted))
            else
              Row(
                children: entries.map((entry) {
                  final isNext = data!.next.key == entry.key;
                  final isPast = entry.value.isBefore(data!.now);
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.only(top: 6),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: isNext ? tokens.acc : tokens.div.withValues(alpha: 0.45),
                            width: isNext ? 2 : 1,
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            _prayerLabel(l10n, entry.key),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
                              color: isNext ? tokens.acc : (isPast ? tokens.muted : tokens.text),
                            ),
                          ),
                          Text(
                            TimeOfDay.fromDateTime(entry.value).format(context),
                            style: TextStyle(fontSize: 10, color: tokens.muted),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  final AppLocalizations l10n;
  final AppTokens tokens;
  final StreakController streak;
  final int totalCategories;

  const _StreakRow({
    required this.l10n,
    required this.tokens,
    required this.streak,
    required this.totalCategories,
  });

  @override
  Widget build(BuildContext context) {
    final current = streak.currentStreak(totalCategories: totalCategories);
    final now = DateTime.now();

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => StreakScreen(totalCategories: totalCategories),
        ),
      ),
      child: GlowCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.streakRowLabel(current),
                    style: TextStyle(fontWeight: FontWeight.w700, color: tokens.text),
                  ),
                  Text(
                    l10n.streakKeepGoing,
                    style: TextStyle(fontSize: 11.5, color: tokens.muted),
                  ),
                ],
              ),
            ),
            Row(
              children: List.generate(14, (i) {
                final day = now.subtract(Duration(days: 13 - i));
                final state = streak.stateFor(day, totalCategories: totalCategories);
                final color = switch (state) {
                  DayCompletion.full => tokens.acc,
                  DayCompletion.partial => tokens.acc.withValues(alpha: 0.4),
                  _ => tokens.text.withValues(alpha: 0.14),
                };
                return Container(
                  width: 5,
                  height: 18,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  color: color,
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final AppLocalizations l10n;
  final AppTokens tokens;

  const _QuickActions({required this.l10n, required this.tokens});

  @override
  Widget build(BuildContext context) {
    final items = [
      (icon: Icons.fingerprint, label: l10n.tasbihCounterTitle, page: const TasbihScreen()),
      (icon: Icons.explore_outlined, label: l10n.qiblaTitle, page: const QiblaScreen()),
      (icon: Icons.favorite_border, label: l10n.navFavorites, page: const FavoritesScreen()),
    ];

    return Row(
      children: items
          .map(
            (item) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => item.page),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
                    decoration: BoxDecoration(
                      color: tokens.tile,
                      border: Border.all(color: tokens.div),
                    ),
                    child: Column(
                      children: [
                        Icon(item.icon, color: tokens.acc, size: 21),
                        const SizedBox(height: 6),
                        Text(
                          item.label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: tokens.text),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
