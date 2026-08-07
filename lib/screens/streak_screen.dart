import '../theme/fonts.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/streak_controller.dart';
import '../controllers/theme_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/hijri_calendar.dart';
import '../theme/accent_theme.dart';
import '../widgets/glow_card.dart';
import '../widgets/live_sky_background.dart';

/// Hijri-month streak calendar -- new in the design handoff. Real per-day
/// completion comes from [StreakController], which records a category as
/// done for the day whenever every one of its azkar reaches zero reps.
class StreakScreen extends StatelessWidget {
  final int totalCategories;

  const StreakScreen({super.key, required this.totalCategories});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = withAccent(
      appTokensOf(context),
      context.watch<ThemeController>().sky.accent,
    );
    final streak = context.watch<StreakController>();
    final langCode = Localizations.localeOf(context).languageCode;

    final current = streak.currentStreak(totalCategories: totalCategories);
    final best = streak.bestStreak(totalCategories: totalCategories);
    final completion = streak.completionRate(totalCategories: totalCategories);

    final today = DateTime.now();
    final hijriToday = hijriFromGregorian(today);
    final monthName = hijriMonthName(hijriToday.month, langCode);

    // The hijri month's days mapped back to gregorian dates, via each day's
    // offset from today -- avoids needing a full hijri->gregorian day-count
    // routine beyond what hijri_calendar.dart already provides.
    const daysInMonth = 30;
    final firstDayOffset = hijriToday.day - 1;
    final monthStart = today.subtract(Duration(days: firstDayOffset));

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(l10n.navStreak),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: l10n.streakCurrentLabel,
                        value: '$current',
                        tokens: t,
                        active: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        label: l10n.streakBestLabel,
                        value: '$best',
                        tokens: t,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        label: l10n.streakCompletionLabel,
                        value: '${(completion * 100).round()}%',
                        tokens: t,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      monthName,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: t.text,
                      ),
                    ),
                    Text(
                      '${hijriToday.year} AH',
                      style: TextStyle(
                        fontFamily: kArabicFontFamily,
                        fontSize: 13,
                        color: t.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: daysInMonth,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemBuilder: (context, index) {
                    final day = monthStart.add(Duration(days: index));
                    final isToday =
                        day.year == today.year &&
                        day.month == today.month &&
                        day.day == today.day;
                    final state = streak.stateFor(
                      day,
                      totalCategories: totalCategories,
                    );
                    final (fill, border, textColor) = switch (state) {
                      DayCompletion.full => (t.acc, t.acc, t.onAcc),
                      DayCompletion.partial => (
                        t.acc.withValues(alpha: 0.34),
                        t.div,
                        t.text,
                      ),
                      DayCompletion.missed => (null, t.div, t.muted),
                      DayCompletion.future => (null, null, t.muted),
                    };
                    return Container(
                      decoration: BoxDecoration(
                        color: fill,
                        border: border != null
                            ? Border.all(color: border)
                            : null,
                        boxShadow: isToday
                            ? [BoxShadow(color: t.glow, blurRadius: 14)]
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(fontSize: 11, color: textColor),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.only(top: 12),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: t.div)),
                  ),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _Legend(
                        color: t.acc,
                        label: l10n.streakFullLabel,
                        tokens: t,
                      ),
                      _Legend(
                        color: t.acc.withValues(alpha: 0.34),
                        label: l10n.streakPartialLabel,
                        tokens: t,
                      ),
                      _Legend(
                        color: Colors.transparent,
                        border: t.div,
                        label: l10n.streakMissedLabel,
                        tokens: t,
                      ),
                    ],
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

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final AppTokens tokens;
  final bool active;

  const _StatCard({
    required this.label,
    required this.value,
    required this.tokens,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      active: active,
      glass: true,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 9.5,
              letterSpacing: 1,
              color: tokens.muted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: tokens.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final Color? border;
  final String label;
  final AppTokens tokens;

  const _Legend({
    required this.color,
    this.border,
    required this.label,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            border: border != null ? Border.all(color: border!) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11, color: tokens.muted)),
      ],
    );
  }
}
