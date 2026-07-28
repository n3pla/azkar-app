import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/favorites_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../services/audio_service.dart';

/// A single dhikr card: tap-to-decrement repeat counter, optional audio
/// playback, favorite toggle, and expandable hadith/virtue/reference details.
/// Extracted from AzkarListScreen so Favorites and Search can reuse it for
/// dhikr drawn from arbitrary categories, not just one fixed list.
class DhikrTile extends StatefulWidget {
  final Dhikr dhikr;

  const DhikrTile({super.key, required this.dhikr});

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

    return Card(
      child: InkWell(
        onTap: _tap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (dhikr.audioUrl != null)
                    IconButton(
                      icon: Icon(
                        isPlaying ? Icons.pause_circle : Icons.play_circle,
                      ),
                      color: Theme.of(context).colorScheme.primary,
                      onPressed: () => context.read<AudioService>().toggle(
                        dhikr.id,
                        dhikr.audioUrl!,
                      ),
                    ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                    ),
                    color: isFavorite ? Colors.red : null,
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
                  fontSize: 24,
                  height: 1.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                dhikr.transliteration,
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              // Skip the translation line in Arabic: the dhikr above
              // is already the original Arabic text, so a "translation"
              // of it back into Arabic would just be a redundant paraphrase.
              if (langCode != 'ar') ...[
                const SizedBox(height: 4),
                Text(dhikr.translationFor(langCode)),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    done ? Icons.check_circle : Icons.touch_app,
                    color: done ? Colors.green : null,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    done ? l10n.doneLabel : l10n.itemsLeftLabel(_remaining),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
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
      ),
    );
  }
}
