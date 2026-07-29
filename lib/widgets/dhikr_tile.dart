import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/favorites_controller.dart';
import '../controllers/streak_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../services/audio_service.dart';
import 'glow_card.dart';

/// A single dhikr card: tap-to-decrement repeat counter, optional audio
/// playback, favorite toggle, and expandable hadith/virtue/reference details.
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

  @override
  void initState() {
    super.initState();
    _remaining = widget.dhikr.repeatCount;
  }

  @override
  void didUpdateWidget(covariant DhikrTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dhikr.id != widget.dhikr.id) {
      _remaining = widget.dhikr.repeatCount;
      _expanded = false;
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
    final playingId = context.watch<AudioService>().playingDhikrId;
    final isPlaying = playingId == dhikr.id;
    final isFavorite = context.watch<FavoritesController>().isFavorite(
      dhikr.id,
    );
    final langCode = Localizations.localeOf(context).languageCode;
    final virtueText = dhikr.virtueFor(langCode);
    final sourceCitationText = dhikr.sourceCitationFor(langCode);
    final hasDetails =
        dhikr.hadithText != null ||
        virtueText != null ||
        sourceCitationText != null;

    final t = appTokensOf(context);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: done ? 0.55 : 1,
      child: GlowCard(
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
                style: const TextStyle(
                  fontFamily: 'Amiri',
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
                    shape: const RoundedRectangleBorder(),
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
                if (_expanded) ...[
                  const Divider(),
                  if (dhikr.hadithText != null) ...[
                    Text(
                      l10n.hadithLabel,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dhikr.hadithText!,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 18,
                        height: 1.7,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (virtueText != null) ...[
                    Text(
                      l10n.virtueLabel,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(virtueText),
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


