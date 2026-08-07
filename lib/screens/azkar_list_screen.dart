import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/favorites_controller.dart';
import '../controllers/streak_controller.dart';
import '../controllers/theme_controller.dart';
import '../data/machine_translations.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../services/audio_service.dart';
import '../theme/badr.dart';
import '../theme/fonts.dart';
import '../utils/category_titles.dart';
import '../widgets/live_sky_background.dart';
import '../widgets/progress_ring.dart';
import 'azkar_browse_screen.dart';

/// The Badr Lite azkar reader: a full-screen takeover showing one dhikr at a
/// time. Tapping anywhere counts a repetition; the segmented bar across the
/// top tracks progress through the category.
class AzkarListScreen extends StatefulWidget {
  final AzkarCategory category;

  /// Which dhikr to open on -- set when the reader is entered from the
  /// category browser rather than from the start of the set.
  final int initialIndex;

  const AzkarListScreen({
    super.key,
    required this.category,
    this.initialIndex = 0,
  });

  @override
  State<AzkarListScreen> createState() => _AzkarListScreenState();
}

class _AzkarListScreenState extends State<AzkarListScreen> {
  late int _index = widget.initialIndex.clamp(
    0,
    widget.category.items.length - 1,
  );
  int _count = 0;
  bool _expanded = false;
  final Set<int> _completed = {};

  Dhikr get _dhikr => widget.category.items[_index];
  bool get _isDone => _count >= _dhikr.repeatCount;

  @override
  void dispose() {
    // Held rather than read in dispose(): the provider lookup needs a mounted
    // element. Leaving the reader must not leave a recitation playing.
    _audio?.stop();
    super.dispose();
  }

  AudioService? _audio;

  /// Every dhikr's narration in the reader's language, keyed by dhikr id.
  /// Empty for a language nothing has been generated for, in which case the
  /// hadith section simply does not appear.
  Map<String, String> _hadiths = const {};

  String? get _hadith => _hadiths[_dhikr.id];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio = context.read<AudioService>();
    final language = Localizations.localeOf(context).languageCode;
    MachineTranslations.azkarHadith(language).then((loaded) {
      if (mounted) setState(() => _hadiths = loaded);
    });
  }

  void _tap() {
    if (_isDone) return;
    HapticFeedback.lightImpact();
    context.read<StreakController>().markTouched();
    setState(() {
      _count++;
      if (_isDone) _completed.add(_index);
    });
    if (_completed.length == widget.category.items.length) {
      context.read<StreakController>().markCategoryCompleted(
        widget.category.id,
      );
    }
  }

  void _go(int delta) {
    final next = _index + delta;
    if (next < 0) return;
    if (next >= widget.category.items.length) {
      // The recitation belongs to the dhikr on screen, so leaving the page
      // stops it rather than letting it play on over the next one.
      context.read<AudioService>().stop();
      Navigator.of(context).pop();
      return;
    }
    _jumpTo(next);
  }

  /// The single place [_index] moves: the repetition counter has to be re-seeded
  /// from [_completed] on every change, whether stepping or jumping.
  void _jumpTo(int next) {
    if (next < 0 || next >= widget.category.items.length) return;
    context.read<AudioService>().stop();
    setState(() {
      _index = next;
      _expanded = false;
      _count = _completed.contains(next)
          ? widget.category.items[next].repeatCount
          : 0;
    });
  }

  Future<void> _openBrowser() async {
    final chosen = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => AzkarBrowseScreen(
          category: widget.category,
          currentIndex: _index,
          completed: _completed,
        ),
      ),
    );
    if (chosen != null) _jumpTo(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.watch<ThemeController>().sky.accent;
    final langCode = Localizations.localeOf(context).languageCode;
    final total = widget.category.items.length;
    final isFavorite = context.select<FavoritesController, bool>(
      (s) => s.isFavorite(_dhikr.id),
    );
    // Audio and attribution only exist for the imported hisnmuslim sets
    // (morning/evening); after-prayer and before-sleep have neither, so both
    // controls stay conditional rather than rendering dead affordances.
    final audioUrl = _dhikr.audioUrl;
    final isPlaying = context.select<AudioService, bool>(
      (s) => s.playingDhikrId == _dhikr.id,
    );
    final sourceCitationText = _dhikr.sourceCitationFor(langCode);
    // Arabic readers get the narration as narrated; everyone else gets it in
    // their own language or not at all. An Arabic hadith in front of a reader
    // who does not read Arabic is decoration, not information.
    final hadithText = langCode == 'ar' ? _dhikr.hadithText : _hadith;
    final hasDetails = hadithText != null || sourceCitationText != null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _tap,
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                    child: Row(
                      children: [
                        _RoundButton(
                          size: 34,
                          onTap: () => Navigator.of(context).maybePop(),
                          child: const Icon(
                            Icons.arrow_back,
                            size: 16,
                            color: Color(0xB8FFFFFF),
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Text(
                            categoryDisplayTitle(l10n, widget.category.id),
                            style: Badr.label(
                              size: 15,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                        _RoundButton(
                          size: 34,
                          onTap: _openBrowser,
                          child: const Icon(
                            Icons.format_list_bulleted,
                            size: 15,
                            color: Color(0xB8FFFFFF),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () => context
                              .read<FavoritesController>()
                              .toggle(_dhikr.id),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            size: 17,
                            color: isFavorite ? accent : Badr.textTertiary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${_index + 1} / $total',
                          style: Badr.eyebrow(
                            size: 11,
                            tracking: 0.1,
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Row(
                      children: [
                        for (var i = 0; i < total; i++) ...[
                          if (i > 0) const SizedBox(width: 4),
                          Expanded(
                            child: Container(
                              height: 3,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                                color: _completed.contains(i)
                                    ? accent
                                    : i == _index
                                    ? Colors.white.withValues(alpha: 0.55)
                                    : Colors.white.withValues(alpha: 0.13),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: BadrGlass(
                          radius: 26,
                          blur: 18,
                          padding: EdgeInsets.zero,
                          fill: Colors.black.withValues(alpha: 0.42),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  30,
                                  24,
                                  26,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      _dhikr.arabic,
                                      textAlign: TextAlign.center,
                                      textDirection: TextDirection.rtl,
                                      style: TextStyle(
                                        fontFamily: kArabicFontFamily,
                                        fontSize: 27,
                                        height: 2.05,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFFF4F6F9),
                                      ),
                                    ),
                                    if (langCode != 'ar') ...[
                                      const SizedBox(height: 20),
                                      Text(
                                        _dhikr.translationFor(langCode),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          height: 1.65,
                                          fontWeight: FontWeight.w300,
                                          color: Colors.white.withValues(
                                            alpha: 0.58,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 18,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.22),
                                  border: Border(
                                    top: BorderSide(
                                      color: Colors.white.withValues(
                                        alpha: 0.1,
                                      ),
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 56,
                                      height: 56,
                                      child: ProgressRing(
                                        progress: _dhikr.repeatCount == 0
                                            ? 1
                                            : _count / _dhikr.repeatCount,
                                        size: 56,
                                        strokeWidth: 3,
                                        trackColor: Colors.white.withValues(
                                          alpha: 0.1,
                                        ),
                                        color: accent,
                                        glowColor: Colors.transparent,
                                        center: Text(
                                          '$_count',
                                          style: Badr.label(
                                            size: 17,
                                            weight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 18),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _isDone
                                                ? l10n.doneLabel
                                                : '× ${_dhikr.repeatCount}',
                                            style: Badr.label(
                                              size: 13,
                                              color: Colors.white.withValues(
                                                alpha: 0.9,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            l10n.tasbihTapAnywhere,
                                            style: Badr.sub(size: 11.5),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      width: 9,
                                      height: 9,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _isDone
                                            ? accent
                                            : Colors.white.withValues(
                                                alpha: 0.16,
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (audioUrl != null || hasDetails)
                                _SourceStrip(
                                  accent: accent,
                                  l10n: l10n,
                                  audioUrl: audioUrl,
                                  isPlaying: isPlaying,
                                  onPlay: () => context
                                      .read<AudioService>()
                                      .toggle(_dhikr.id, audioUrl!),
                                  hasDetails: hasDetails,
                                  expanded: _expanded,
                                  onToggleDetails: () =>
                                      setState(() => _expanded = !_expanded),
                                  hadithText: hadithText,
                                  isArabic: langCode == 'ar',
                                  sourceCitationText: sourceCitationText,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ReaderButton(
                            label: l10n.previousLabel,
                            onTap: _index == 0 ? null : () => _go(-1),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: _ReaderButton(
                            label: _index == total - 1
                                ? l10n.doneLabel
                                : l10n.nextLabel,
                            accent: accent,
                            onTap: () => _go(1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The recitation + attribution footer under the dhikr card: a play/pause
/// control for the hisnmuslim audio and an expandable hadith /
/// reference block. Same content `DhikrTile` shows on Favorites and Search --
/// it was dropped from the reader when the full-screen redesign landed.
class _SourceStrip extends StatelessWidget {
  final Color accent;
  final AppLocalizations l10n;
  final String? audioUrl;
  final bool isPlaying;
  final VoidCallback onPlay;
  final bool hasDetails;
  final bool expanded;
  final VoidCallback onToggleDetails;
  final String? hadithText;

  /// Whether [hadithText] is the original Arabic narration rather than a
  /// translation of it -- they are set very differently.
  final bool isArabic;
  final String? sourceCitationText;

  const _SourceStrip({
    required this.accent,
    required this.l10n,
    required this.audioUrl,
    required this.isPlaying,
    required this.onPlay,
    required this.hasDetails,
    required this.expanded,
    required this.onToggleDetails,
    required this.hadithText,
    required this.isArabic,
    required this.sourceCitationText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (audioUrl != null) ...[
                _RoundButton(
                  size: 38,
                  onTap: onPlay,
                  child: Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    size: 19,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              if (hasDetails)
                Expanded(
                  child: GestureDetector(
                    onTap: onToggleDetails,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            (expanded ? l10n.showLessLabel : l10n.showMoreLabel)
                                .toUpperCase(),
                            style: Badr.eyebrow(size: 10, color: accent),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          expanded ? Icons.expand_less : Icons.expand_more,
                          size: 16,
                          color: accent,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          // What is behind the toggle, in the reader's own language -- the
          // label alone does not say whether it is worth opening.
          if (hasDetails && !expanded) ...[
            const SizedBox(height: 4),
            Text(l10n.azkarDetailsHint, style: Badr.sub(size: 10.5)),
          ],
          if (expanded && hasDetails) ...[
            const SizedBox(height: 14),
            if (hadithText != null) ...[
              Text(l10n.hadithLabel.toUpperCase(), style: Badr.eyebrow()),
              const SizedBox(height: 6),
              if (isArabic)
                Text(
                  hadithText!,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: kArabicFontFamily,
                    fontSize: 18,
                    height: 1.9,
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                )
              else ...[
                Text(
                  hadithText!,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.6,
                    fontWeight: FontWeight.w300,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 6),
                Text(l10n.machineTranslationNote, style: Badr.sub(size: 10)),
              ],
              const SizedBox(height: 14),
            ],
            if (sourceCitationText != null)
              Text(
                '${l10n.referenceLabel}: $sourceCitationText',
                style: Badr.sub(
                  size: 11.5,
                ).copyWith(fontStyle: FontStyle.italic),
              ),
          ],
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final double size;
  final Widget child;
  final VoidCallback onTap;

  const _RoundButton({
    required this.size,
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.32),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: child,
      ),
    );
  }
}

/// Ghost "Previous" / accent-bordered "Next" at the bottom of the reader.
class _ReaderButton extends StatelessWidget {
  final String label;
  final Color? accent;
  final VoidCallback? onTap;

  const _ReaderButton({required this.label, this.accent, this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.black.withValues(alpha: accent == null ? 0.34 : 0.44),
            border: Border.all(
              color: accent ?? Colors.white.withValues(alpha: 0.12),
            ),
          ),
          child: Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              height: 1,
              fontWeight: accent == null ? FontWeight.w500 : FontWeight.w600,
              letterSpacing: 1.32,
              color: accent == null
                  ? Colors.white.withValues(alpha: 0.66)
                  : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
