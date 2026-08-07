import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/locale_controller.dart';
import '../controllers/prayer_settings_controller.dart';
import '../controllers/quran_settings_controller.dart';
import '../controllers/theme_controller.dart';
import '../data/reciters.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/prayer_time_service.dart';
import '../theme/accent_theme.dart';
import '../theme/app_theme.dart';
import '../theme/sky_theme.dart';
import '../utils/prayer_method_names.dart';
import '../widgets/badr_logo.dart';
import '../widgets/glow_card.dart';
import 'manual_location_screen.dart';

/// Mirrors `version:` in pubspec.yaml -- shown in the Settings footer.
const _appVersion = '1.0.0';

String _manualLocationLabel(BuildContext context) {
  final settings = context.read<PrayerSettingsController>();
  return '${settings.manualLatitude!.toStringAsFixed(2)}, '
      '${settings.manualLongitude!.toStringAsFixed(2)}';
}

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
    final themeController = context.watch<ThemeController>();
    final t = withAccent(appTokensOf(context), themeController.sky.accent);
    final currentCode = context.watch<LocaleController>().locale.languageCode;
    final currentMethod = context.watch<PrayerSettingsController>().method;
    final currentMadhab = context.watch<PrayerSettingsController>().madhab;
    final currentSource = context.watch<PrayerSettingsController>().source;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _LogoLockup(l10n: l10n, tokens: t),
        const SizedBox(height: 22),
        _SectionLabel(l10n.settingsAppearanceHeader, tokens: t),
        _BackgroundSection(l10n: l10n, tokens: t),
        // The palette only shapes the live sky's own colours, so it has
        // nothing to say while a flat background is selected.
        if (themeController.isLiveSky) ...[
          const SizedBox(height: 14),
          _SkyPaletteSection(
            l10n: l10n,
            tokens: t,
            themeController: themeController,
          ),
        ],
        const SizedBox(height: 20),
        _SectionLabel(l10n.settingsCountdownHeader, tokens: t),
        // Each option renders itself as its own example, as in the design.
        Row(
          children: [
            for (final option in [
              (long: false, label: l10n.countdownFormatCompact),
              (long: true, label: l10n.countdownFormatLong),
            ])
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: option.long ? 0 : 8),
                  child: _CountdownFormatButton(
                    label: option.label,
                    selected:
                        context
                            .watch<PrayerSettingsController>()
                            .countdownLong ==
                        option.long,
                    tokens: t,
                    onTap: () => context
                        .read<PrayerSettingsController>()
                        .setCountdownLong(option.long),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _SectionLabel(l10n.settingsLanguageHeader, tokens: t),
        // One pill per language, side by side, as in the design.
        Row(
          children: [
            for (final language in _languages) ...[
              if (language != _languages.first) const SizedBox(width: 8),
              Expanded(
                child: _CountdownFormatButton(
                  label: language.nativeName,
                  selected: currentCode == language.code,
                  tokens: t,
                  onTap: () => context.read<LocaleController>().setLocale(
                    Locale(language.code),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        // The list is too long to sit inline: one row shows the current pick
        // and opens the rest in a sheet, so the label lives on the row itself.
        _MetaRow(
          label: l10n.settingsCalculationMethodHeader,
          value: prayerMethodName(currentMethod),
          tokens: t,
          valueColor: t.acc,
          onTap: () => _showMethodSheet(context, t),
        ),
        const SizedBox(height: 20),
        _SectionLabel(l10n.settingsAsrMethodHeader, tokens: t),
        Row(
          children: [
            for (final option in [
              (
                madhab: AsrMadhab.standard,
                label: l10n.asrStandardLabel,
                sub: l10n.asrStandardDescription,
              ),
              (
                madhab: AsrMadhab.hanafi,
                label: l10n.asrHanafiLabel,
                sub: l10n.asrHanafiDescription,
              ),
            ]) ...[
              if (option.madhab != AsrMadhab.standard) const SizedBox(width: 8),
              Expanded(
                child: _CountdownFormatButton(
                  label: '${option.label}\n${option.sub}',
                  selected: currentMadhab == option.madhab,
                  tokens: t,
                  onTap: () => context
                      .read<PrayerSettingsController>()
                      .setMadhab(option.madhab),
                ),
              ),
            ],
          ],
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
                onTap: () => context.read<PrayerSettingsController>().setSource(
                  PrayerSource.online,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SegmentButton(
                label: l10n.prayerSourceOffline,
                icon: Icons.cloud_off_outlined,
                selected: currentSource == PrayerSource.offline,
                tokens: t,
                onTap: () => context.read<PrayerSettingsController>().setSource(
                  PrayerSource.offline,
                ),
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
                _ReminderRow(
                  label: l10n.reminderMorningAzkar,
                  sub: l10n.comingSoonLabel,
                  tokens: t,
                ),
                _ReminderRow(
                  label: l10n.reminderEveningAzkar,
                  sub: l10n.comingSoonLabel,
                  tokens: t,
                ),
                _ReminderRow(
                  label: l10n.reminderPrayerTimes,
                  sub: l10n.comingSoonLabel,
                  tokens: t,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            l10n.comingSoonLabel,
            style: TextStyle(fontSize: 10.5, color: t.muted),
          ),
        ),
        const SizedBox(height: 20),
        _SectionLabel(l10n.settingsQuranHeader, tokens: t),
        _QuranSettings(tokens: t),
        const SizedBox(height: 12),
        _MetaRow(
          label: l10n.settingsLocationLabel,
          value: context.watch<PrayerSettingsController>().hasManualLocation
              ? _manualLocationLabel(context)
              : l10n.enterLocationManuallyButton,
          tokens: t,
          valueColor: t.acc,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ManualLocationScreen()),
          ),
        ),
        _MetaRow(
          label: l10n.settingsVersionLabel,
          value: _appVersion,
          tokens: t,
        ),
        const SizedBox(height: 14),
        Text(
          l10n.settingsDisclaimer,
          style: TextStyle(fontSize: 10.5, height: 1.45, color: t.muted),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Reciter and the two Quran display toggles.
///
/// Reciters come from a bundled asset, so the picker works offline.
class _QuranSettings extends StatefulWidget {
  final AppTokens tokens;

  const _QuranSettings({required this.tokens});

  @override
  State<_QuranSettings> createState() => _QuranSettingsState();
}

class _QuranSettingsState extends State<_QuranSettings> {
  late final Future<List<Reciter>> _reciters = loadReciters();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = widget.tokens;
    final settings = context.watch<QuranSettingsController>();

    return Column(
      children: [
        FutureBuilder<List<Reciter>>(
          future: _reciters,
          builder: (context, snapshot) {
            final list = snapshot.data ?? const <Reciter>[];
            final current = list
                .where((r) => r.id == settings.recitationId)
                .firstOrNull;
            return _MetaRow(
              label: l10n.settingsReciterLabel,
              value: current?.name ?? '…',
              tokens: t,
              valueColor: t.acc,
              onTap: list.isEmpty
                  ? null
                  : () => _showOptionSheet<Reciter>(
                      context,
                      t,
                      l10n.settingsReciterLabel,
                      list,
                      (r) => r.name,
                      (r) => r.id == settings.recitationId,
                      (r) => context
                          .read<QuranSettingsController>()
                          .setRecitationId(r.id),
                    ),
            );
          },
        ),
        _SwitchRow(
          label: l10n.settingsTajweedLabel,
          value: settings.tajweed,
          tokens: t,
          onChanged: (v) =>
              context.read<QuranSettingsController>().setTajweed(v),
        ),
        // The colour key lives in the reader (the info button next to the
        // tajweed toggle) -- it is only readable next to a coloured verse.
        _SwitchRow(
          label: l10n.quranHighlightWordsLabel,
          value: settings.highlightWords,
          tokens: t,
          onChanged: (v) =>
              context.read<QuranSettingsController>().setHighlightWords(v),
        ),
        _SwitchRow(
          label: l10n.settingsWordByWordLabel,
          value: settings.wordByWord,
          tokens: t,
          onChanged: (v) =>
              context.read<QuranSettingsController>().setWordByWord(v),
        ),
      ],
    );
  }
}

/// A settings row carrying a switch, styled like [_MetaRow].
class _SwitchRow extends StatelessWidget {
  final String label;
  final bool value;
  final AppTokens tokens;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.label,
    required this.value,
    required this.tokens,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 4),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: tokens.text.withValues(alpha: 0.06)),
      ),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 14, color: tokens.text),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: tokens.acc,
        ),
      ],
    ),
  );
}

/// The same bottom sheet [_showMethodSheet] uses, for any list of options.
Future<void> _showOptionSheet<T>(
  BuildContext context,
  AppTokens tokens,
  String title,
  List<T> options,
  String Function(T) labelOf,
  bool Function(T) isSelected,
  void Function(T) onSelect,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(sheetContext).size.height * 0.7,
        ),
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
        decoration: BoxDecoration(
          color: const Color(0xFF12141A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: tokens.div),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: tokens.div,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            _SectionLabel(title, tokens: tokens),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final option in options)
                    _OptionRow(
                      title: labelOf(option),
                      selected: isSelected(option),
                      tokens: tokens,
                      onTap: () {
                        onSelect(option);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The design's Settings header: the Badr mark, the wordmark, and the screen
/// name beneath it.
class _LogoLockup extends StatelessWidget {
  final AppLocalizations l10n;
  final AppTokens tokens;

  const _LogoLockup({required this.l10n, required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        BadrLogo(size: 30, color: tokens.text),
        const SizedBox(width: 11),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BADR',
              style: TextStyle(
                fontSize: 19,
                height: 1,
                fontWeight: FontWeight.w600,
                letterSpacing: 3,
                color: tokens.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.navSettings,
              style: TextStyle(
                fontSize: 10.5,
                height: 1,
                fontWeight: FontWeight.w300,
                letterSpacing: 0.5,
                color: tokens.muted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A countdown-format choice that previews itself ("2h 36m" / "2 hours 36
/// minutes"), per the design.
class _CountdownFormatButton extends StatelessWidget {
  final String label;
  final bool selected;
  final AppTokens tokens;
  final VoidCallback onTap;

  const _CountdownFormatButton({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: selected ? 0.44 : 0.22),
          border: Border.all(color: selected ? tokens.acc : tokens.div),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected ? tokens.text : tokens.muted,
          ),
        ),
      ),
    );
  }
}

/// A label/value row with a hairline under it -- the Location and Version
/// rows that close the design's Settings screen.
class _MetaRow extends StatelessWidget {
  final String label;
  final String value;
  final AppTokens tokens;
  final Color? valueColor;
  final VoidCallback? onTap;

  const _MetaRow({
    required this.label,
    required this.value,
    required this.tokens,
    this.valueColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: tokens.text.withValues(alpha: 0.06)),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 14, color: tokens.text),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                letterSpacing: 1,
                color: valueColor ?? tokens.muted,
              ),
            ),
          ],
        ),
      ),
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

/// The calculation-method list, opened from the Settings row rather than
/// spilling fifteen rows down the page. Selecting closes the sheet.
Future<void> _showMethodSheet(BuildContext context, AppTokens tokens) {
  final l10n = AppLocalizations.of(context)!;
  final settings = context.read<PrayerSettingsController>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(sheetContext).size.height * 0.7,
        ),
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
        decoration: BoxDecoration(
          color: const Color(0xFF12141A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: tokens.div),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: tokens.div,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            _SectionLabel(l10n.settingsCalculationMethodHeader, tokens: tokens),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final method in PrayerCalculationMethod.values)
                    _OptionRow(
                      title: prayerMethodName(method),
                      selected: settings.method == method,
                      tokens: tokens,
                      onTap: () {
                        settings.setMethod(method);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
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
            Expanded(
              child: Text(title, style: TextStyle(color: tokens.text)),
            ),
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
          borderRadius: BorderRadius.circular(AppRadius.card),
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

/// A label + sub-label row with the design's 42x24 toggle: white knob that
/// slides 3px -> 21px over 220ms, accent track when on.
class _ReminderRow extends StatelessWidget {
  final String label;
  final String? sub;
  final AppTokens tokens;

  const _ReminderRow({required this.label, required this.tokens, this.sub});

  // No reminder is schedulable yet, so every one of these renders off.
  static const bool value = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: tokens.text.withValues(alpha: 0.06)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: tokens.text.withValues(alpha: 0.8),
                  ),
                ),
                if (sub != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    sub!,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w300,
                      color: tokens.text.withValues(alpha: 0.32),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 42,
            height: 24,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: value
                        ? tokens.acc
                        : Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  left: value ? 21 : 3,
                  top: 3,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x66000000),
                          blurRadius: 3,
                          offset: Offset(0, 1),
                        ),
                      ],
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

/// The Badr Lite design's Appearance section: pick one of the three live-sky
/// palettes (the accent everywhere else in the app derives from whichever is
/// selected here), replacing the old manual 8-preset/hue-rail accent picker.
class _SkyPaletteSection extends StatelessWidget {
  final AppLocalizations l10n;
  final AppTokens tokens;
  final ThemeController themeController;

  const _SkyPaletteSection({
    required this.l10n,
    required this.tokens,
    required this.themeController,
  });

  @override
  Widget build(BuildContext context) {
    final options = [
      (
        palette: SkyPalette.full,
        name: l10n.skyFull,
        desc: l10n.skyFullDesc,
        swatch: const [Color(0xFF100828), Color(0xFF701430), Color(0xFFF05010)],
      ),
      (
        palette: SkyPalette.calm,
        name: l10n.skyCalm,
        desc: l10n.skyCalmDesc,
        swatch: const [Color(0xFF0A1424), Color(0xFF2E4A6B), Color(0xFFC9B98E)],
      ),
      (
        palette: SkyPalette.warm,
        name: l10n.skyWarm,
        desc: l10n.skyWarmDesc,
        swatch: const [Color(0xFF181009), Color(0xFF8A5A1E), Color(0xFFF2C069)],
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: options.map((o) {
        final selected = themeController.skyPalette == o.palette;
        return Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: GestureDetector(
            onTap: () =>
                context.read<ThemeController>().setSkyPalette(o.palette),
            child: GlowCard(
              glass: true,
              active: selected,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: o.swatch,
                      ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          o.name,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: tokens.text,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          o.desc,
                          style: TextStyle(fontSize: 11, color: tokens.muted),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? tokens.acc : Colors.transparent,
                      border: Border.all(
                        color: selected ? tokens.acc : tokens.div,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// The background picker: the live sky, or one of the flat schemes.
///
/// Swatches rather than a list of names -- the choice is entirely visual, and
/// a row of words would say nothing about what any of them look like. Tapping
/// records the tap position so the skin transition sweeps out from the finger.
class _BackgroundSection extends StatelessWidget {
  final AppLocalizations l10n;
  final AppTokens tokens;

  const _BackgroundSection({required this.l10n, required this.tokens});

  String _label(AppBackground background) => switch (background) {
    AppBackground.sky => l10n.backgroundSky,
    AppBackground.black => l10n.backgroundBlack,
    AppBackground.midnight => l10n.backgroundMidnight,
    AppBackground.sand => l10n.backgroundSand,
    AppBackground.olive => l10n.backgroundOlive,
    AppBackground.plum => l10n.backgroundPlum,
    AppBackground.rose => l10n.backgroundRose,
    AppBackground.blush => l10n.backgroundBlush,
  };

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ThemeController>();

    return Wrap(
      spacing: 10,
      runSpacing: 12,
      children: [
        for (final background in AppBackground.values)
          _BackgroundSwatch(
            label: _label(background),
            background: background,
            selected: controller.background == background,
            accent: controller.sky.accent,
            // The live sky swatch shows the sky as it is right now, not a
            // stand-in -- at 3am it is nearly black, and that is honest.
            liveColors: background == AppBackground.sky
                ? controller.sky
                : null,
          ),
      ],
    );
  }
}

class _BackgroundSwatch extends StatelessWidget {
  final String label;
  final AppBackground background;
  final bool selected;
  final Color accent;
  final SkyColors? liveColors;

  const _BackgroundSwatch({
    required this.label,
    required this.background,
    required this.selected,
    required this.accent,
    this.liveColors,
  });

  @override
  Widget build(BuildContext context) {
    final colors = liveColors ?? background.colors;

    return GestureDetector(
      onTapDown: (details) => context.read<ThemeController>().setBackground(
        background,
        origin: details.globalPosition,
      ),
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [colors.zenith, colors.lower, colors.horizon],
                ),
                border: Border.all(
                  color: selected
                      ? accent
                      : Colors.white.withValues(alpha: 0.12),
                  width: selected ? 1.6 : 1,
                ),
              ),
              // A dot of each scheme's own accent, which is what the rest of
              // the UI will pick up if this one is chosen.
              child: Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: background.accent,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
