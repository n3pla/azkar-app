import '../theme/fonts.dart';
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
import '../theme/accent_theme.dart';
import '../theme/app_theme.dart';
import 'glow_card.dart';

/// A single dhikr card: tap-to-decrement repeat counter, optional audio
/// playback, favorite toggle, and expandable hadith/reference details.
/// Extracted from AzkarListScreen so Favorites and Search can reuse it for
/// dhikr drawn from arbitrary categories, not just one fixed list.
class DhikrTile extends StatefulWidget {
  final Dhikr dhikr;

  /// 1-based position and category size, for the "01 / 03" index label.
  /// Null in contexts (Favorites, Search) with no single owning category.
  final int? index;
  final int? total;

  /// Called once when this dhikr's reps first reach zero -- lets a parent
  /// screen track category-wide completion for the Streak feature.
  final VoidCallback? onCompleted;

  const DhikrTile({
    super.key,
    required this.dhikr,
    this.index,
    this.total,
    this.onCompleted,
  });

  @override
  State<DhikrTile> createState() => _DhikrTileState();
}

class _DhikrTileState extends State<DhikrTile> {
  late int _remaining;
  bool _expanded = false;

  /// The narration in the reader's language, once the overlay has loaded.
  /// Null until then, and for a language nothing was generated for.
  String? _hadith;

  @override
  void initState() {
    super.initState();
    _remaining = widget.dhikr.repeatCount;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadHadith();
  }

  Future<void> _loadHadith() async {
    final language = Localizations.localeOf(context).languageCode;
    final id = widget.dhikr.id;
    final translations = await MachineTranslations.azkarHadith(language);
    if (!mounted || widget.dhikr.id != id) return;
    setState(() => _hadith = translations[id]);
  }

  @override
  void didUpdateWidget(covariant DhikrTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dhikr.id != widget.dhikr.id) {
      _remaining = widget.dhikr.repeatCount;
      _expanded = false;
      _hadith = null;
      _loadHadith();
    }
  }

  void _tap() {
    if (_remaining <= 0) return;
    HapticFeedback.lightImpact();
    setState(() => _remaining--);
    context.read<StreakController>().markTouched();
    if (_remaining == 0) widget.onCompleted?.call();
  }

  void _toggleExpanded() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dhikr = widget.dhikr;
    final done = _remaining <= 0;
    final isPlaying = context.select<AudioService, bool>(
      (s) => s.playingDhikrId == dhikr.id,
    );
    final isFavorite = context.select<FavoritesController, bool>(
      (s) => s.isFavorite(dhikr.id),
    );
    final langCode = Localizations.localeOf(context).languageCode;
    final sourceCitationText = dhikr.sourceCitationFor(langCode);
    // Arabic readers get the narration as narrated; everyone else gets it in
    // their own language or not at all. Showing an Arabic hadith to a reader
    // who does not read Arabic is decoration, not information.
    final hadithText = langCode == 'ar' ? dhikr.hadithText : _hadith;
    final hasDetails = hadithText != null || sourceCitationText != null;

    final t = withAccent(
      appTokensOf(context),
      context.watch<ThemeController>().sky.accent,
    );

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: done ? 0.55 : 1,
      child: GlowCard(
        glass: true,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (widget.index != null && widget.total != null)
                  Text(
                    '${widget.index!.toString().padLeft(2, '0')} / ${widget.total!.toString().padLeft(2, '0')}',
                    style: TextStyle(fontSize: 10, color: t.muted),
                  ),
                const Spacer(),
                if (dhikr.audioUrl != null)
                  IconButton(
                    icon: Icon(
                      isPlaying ? Icons.pause_circle : Icons.play_circle,
                    ),
                    color: t.acc,
                    onPressed: () => context.read<AudioService>().toggle(
                      dhikr.id,
                      dhikr.audioUrl!,
                    ),
                  ),
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                  ),
                  color: isFavorite ? t.acc : t.muted,
                  onPressed: () =>
                      context.read<FavoritesController>().toggle(dhikr.id),
                ),
              ],
            ),
            Text(
              dhikr.arabic,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: kArabicFontFamily,
                fontSize: 21,
                height: 2.05,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              dhikr.transliteration,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: 11.5,
                fontStyle: FontStyle.italic,
                color: t.acc,
              ),
            ),
            // Skip the translation line in Arabic: the dhikr above
            // is already the original Arabic text, so a "translation"
            // of it back into Arabic would just be a redundant paraphrase.
            if (langCode != 'ar') ...[
              const SizedBox(height: 4),
              Text(
                dhikr.translationFor(langCode),
                style: TextStyle(fontSize: 12.5, color: t.muted),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: done ? null : _tap,
                style: OutlinedButton.styleFrom(
                  backgroundColor: done ? null : t.acc.withValues(alpha: 0.16),
                  side: BorderSide(color: done ? t.div : t.acc),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shadowColor: done ? null : t.glow,
                  elevation: done ? 0 : 6,
                ),
                child: Text(
                  done ? l10n.doneLabel : l10n.itemsLeftLabel(_remaining),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: done ? t.muted : t.acc,
                  ),
                ),
              ),
            ),
            if (hasDetails) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _toggleExpanded,
                  child: Text(
                    _expanded ? l10n.showLessLabel : l10n.showMoreLabel,
                  ),
                ),
              ),
              // What is behind the toggle, in the reader's own language.
              if (!_expanded)
                Text(
                  l10n.azkarDetailsHint,
                  style: TextStyle(fontSize: 10.5, color: t.muted),
                ),
              if (_expanded) ...[
                const Divider(),
                if (hadithText != null) ...[
                  Text(
                    l10n.hadithLabel,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  if (langCode == 'ar')
                    Text(
                      hadithText,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: kArabicFontFamily,
                        fontSize: 18,
                        height: 1.7,
                      ),
                    )
                  else ...[
                    Text(
                      hadithText,
                      style: const TextStyle(fontSize: 13, height: 1.55),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.machineTranslationNote,
                      style: TextStyle(fontSize: 10, color: t.muted),
                    ),
                  ],
                  const SizedBox(height: 8),
                ],
                if (sourceCitationText != null)
                  Text(
                    '${l10n.referenceLabel}: $sourceCitationText',
                    style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      fontSize: 12,
                    ),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
