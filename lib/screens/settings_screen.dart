import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/locale_controller.dart';
import '../controllers/prayer_settings_controller.dart';
import '../controllers/theme_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/prayer_time_service.dart';
import '../theme/accent_theme.dart';
import '../utils/prayer_method_names.dart';
import '../widgets/glow_card.dart';
import '../widgets/skin_transition.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _languages = [
    (code: 'en', nativeName: 'English'),
    (code: 'ar', nativeName: 'العربية'),
    (code: 'ru', nativeName: 'Русский'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = appTokensOf(context);
    final currentCode = context.watch<LocaleController>().locale.languageCode;
    final currentMethod = context.watch<PrayerSettingsController>().method;
    final currentSource = context.watch<PrayerSettingsController>().source;
    final themeController = context.watch<ThemeController>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionLabel(l10n.settingsAppearanceHeader, tokens: t),
        Builder(
          builder: (tileContext) {
            var tapPosition = Offset.zero;
            return Listener(
              onPointerDown: (event) => tapPosition = event.position,
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentButton(
                      label: l10n.appearanceLight,
                      icon: Icons.light_mode_outlined,
                      selected: !themeController.dark,
                      tokens: t,
                      onTap: () => SkinTransitionOverlay.of(tileContext).reveal(
                        origin: tapPosition,
                        applyChange: () => tileContext
                            .read<ThemeController>()
                            .setDark(false, origin: tapPosition),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SegmentButton(
                      label: l10n.appearanceDark,
                      icon: Icons.dark_mode_outlined,
                      selected: themeController.dark,
                      tokens: t,
                      onTap: () => SkinTransitionOverlay.of(tileContext).reveal(
                        origin: tapPosition,
                        applyChange: () => tileContext
                            .read<ThemeController>()
                            .setDark(true, origin: tapPosition),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        _AccentSection(l10n: l10n, tokens: t, themeController: themeController),
        const SizedBox(height: 20),
        _SectionLabel(l10n.settingsLanguageHeader, tokens: t),
        for (final language in _languages)
          _OptionRow(
            title: language.nativeName,
            selected: currentCode == language.code,
            tokens: t,
            onTap: () => context.read<LocaleController>().setLocale(Locale(language.code)),
          ),
        const SizedBox(height: 20),
        _SectionLabel(l10n.settingsCalculationMethodHeader, tokens: t),
        for (final method in PrayerCalculationMethod.values)
          _OptionRow(
            title: prayerMethodName(method),
            selected: currentMethod == method,
            tokens: t,
            onTap: () => context.read<PrayerSettingsController>().setMethod(method),
          ),
        const SizedBox(height: 12),
        _SectionLabel(l10n.settingsPrayerSourceHeader, tokens: t),
        Row(
          children: [
            Expanded(
              child: _SegmentButton(
                label: l10n.prayerSourceOnline,
                icon: Icons.cloud_outlined,
                selected: currentSource == PrayerSource.online,
                tokens: t,
                onTap: () =>
                    context.read<PrayerSettingsController>().setSource(PrayerSource.online),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SegmentButton(
                label: l10n.prayerSourceOffline,
                icon: Icons.cloud_off_outlined,
                selected: currentSource == PrayerSource.offline,
                tokens: t,
                onTap: () =>
                    context.read<PrayerSettingsController>().setSource(PrayerSource.offline),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          currentSource == PrayerSource.online
              ? l10n.prayerSourceOnlineDescription
              : l10n.prayerSourceOfflineDescription,
          style: TextStyle(fontSize: 11.5, color: t.muted),
        ),
        const SizedBox(height: 20),
        _SectionLabel(l10n.settingsRemindersHeader, tokens: t),
        // Reminder toggles are visual only for now -- no notification
        // scheduling exists in the app yet, so they're disabled rather than
        // presenting a fake enabled state.
        Opacity(
          opacity: 0.5,
          child: IgnorePointer(
            child: Column(
              children: [
                _ReminderRow(label: l10n.reminderMorningAzkar, tokens: t),
                _ReminderRow(label: l10n.reminderEveningAzkar, tokens: t),
                _ReminderRow(label: l10n.reminderPrayerTimes, tokens: t),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(l10n.comingSoonLabel, style: TextStyle(fontSize: 10.5, color: t.muted)),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final AppTokens tokens;
  const _SectionLabel(this.text, {required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
          color: tokens.muted,
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  final String title;
  final bool selected;
  final AppTokens tokens;
  final VoidCallback onTap;

  const _OptionRow({
    required this.title,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(child: Text(title, style: TextStyle(color: tokens.text))),
            if (selected) Icon(Icons.check_circle, color: tokens.acc, size: 18),
          ],
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final AppTokens tokens;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? tokens.acc : null,
          border: Border.all(color: selected ? tokens.acc : tokens.div),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: selected ? tokens.onAcc : tokens.muted),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? tokens.onAcc : tokens.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderRow extends StatelessWidget {
  final String label;
  final AppTokens tokens;
  const _ReminderRow({required this.label, required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(color: tokens.text))),
          Container(
            width: 38,
            height: 21,
            decoration: BoxDecoration(
              color: tokens.text.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(color: tokens.bg, shape: BoxShape.circle),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccentSection extends StatelessWidget {
  final AppLocalizations l10n;
  final AppTokens tokens;
  final ThemeController themeController;

  const _AccentSection({
    required this.l10n,
    required this.tokens,
    required this.themeController,
  });

  @override
  Widget build(BuildContext context) {
    final currentHex =
        '#${themeController.accent.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.settingsAccentHeader.toUpperCase(),
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: tokens.muted,
              ),
            ),
            Text(
              currentHex,
              style: TextStyle(fontSize: 9.5, fontFamily: 'monospace', color: tokens.acc),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          children: accentPresets.map((preset) {
            final selected = preset.color.toARGB32() == themeController.accent.toARGB32();
            final labelColor =
                relLum(preset.color) > 0.35 ? Colors.black : Colors.white;
            return Builder(
              builder: (tileContext) {
                var tapPosition = Offset.zero;
                return Listener(
                  onPointerDown: (event) => tapPosition = event.position,
                  child: GestureDetector(
                    onTap: () => SkinTransitionOverlay.of(tileContext).reveal(
                      origin: tapPosition,
                      applyChange: () => tileContext
                          .read<ThemeController>()
                          .setAccent(preset.color, origin: tapPosition),
                    ),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: selected ? preset.color.withValues(alpha: 0.25) : null,
                          border: Border.all(color: selected ? tokens.acc : tokens.div),
                          boxShadow: selected
                              ? [BoxShadow(color: tokens.glow, blurRadius: 16)]
                              : null,
                        ),
                        padding: const EdgeInsets.all(5),
                        child: Stack(
                          children: [
                            Positioned.fill(child: Container(color: preset.color)),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Container(
                                color: preset.color,
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Text(
                                  preset.name.toUpperCase(),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w700,
                                    color: labelColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Text(l10n.accentCustomHue, style: TextStyle(fontSize: 10.5, color: tokens.muted)),
        const SizedBox(height: 6),
        _HueRail(tokens: tokens, themeController: themeController),
        const SizedBox(height: 14),
        Text(l10n.accentDerivedTokens, style: TextStyle(fontSize: 10.5, color: tokens.muted)),
        const SizedBox(height: 6),
        Row(
          children: [
            _TokenChip('bg', tokens.bg),
            _TokenChip('surf', tokens.surface),
            _TokenChip('tile', tokens.tile),
            _TokenChip('div', tokens.div),
            _TokenChip('acc', tokens.acc),
            _TokenChip('acc2', tokens.acc2),
            _TokenChip('text', tokens.text),
          ],
        ),
      ],
    );
  }
}

class _HueRail extends StatelessWidget {
  final AppTokens tokens;
  final ThemeController themeController;

  const _HueRail({required this.tokens, required this.themeController});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (tileContext) {
        void handle(DragUpdateDetails details, BoxConstraints constraints, Offset globalPos) {
          final box = tileContext.findRenderObject() as RenderBox;
          final local = box.globalToLocal(details.globalPosition);
          final pct = (local.dx / box.size.width).clamp(0.0, 1.0);
          tileContext
              .read<ThemeController>()
              .setAccent(hueToAccent(pct * 359), origin: globalPos);
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              onPanUpdate: (details) => handle(details, constraints, details.globalPosition),
              onTapDown: (details) {
                final box = tileContext.findRenderObject() as RenderBox;
                final local = box.globalToLocal(details.globalPosition);
                final pct = (local.dx / box.size.width).clamp(0.0, 1.0);
                context.read<ThemeController>().setAccent(hueToAccent(pct * 359));
              },
              child: Container(
                height: 26,
                decoration: BoxDecoration(
                  border: Border.all(color: tokens.div),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFE53935),
                      Color(0xFFF2C41E),
                      Color(0xFF43D17A),
                      Color(0xFF2ECFE5),
                      Color(0xFF4F7BF2),
                      Color(0xFFA65CF2),
                      Color(0xFFE53935),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TokenChip extends StatelessWidget {
  final String label;
  final Color color;
  const _TokenChip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(height: 20, color: color),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 7)),
        ],
      ),
    );
  }
}
