import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../services/audio_service.dart';
import '../utils/category_titles.dart';

class AzkarListScreen extends StatefulWidget {
  final AzkarCategory category;

  const AzkarListScreen({super.key, required this.category});

  @override
  State<AzkarListScreen> createState() => _AzkarListScreenState();
}

class _AzkarListScreenState extends State<AzkarListScreen> {
  late List<int> _remaining;
  late List<bool> _expanded;

  @override
  void initState() {
    super.initState();
    _remaining = widget.category.items.map((d) => d.repeatCount).toList();
    _expanded = List<bool>.filled(widget.category.items.length, false);
  }

  void _tap(int index) {
    if (_remaining[index] <= 0) return;
    HapticFeedback.lightImpact();
    setState(() => _remaining[index]--);
  }

  void _toggleExpanded(int index) {
    setState(() => _expanded[index] = !_expanded[index]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryDisplayTitle(l10n, widget.category.id)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: widget.category.items.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final dhikr = widget.category.items[index];
          final remaining = _remaining[index];
          final done = remaining <= 0;
          final playingId = context.watch<AudioService>().playingDhikrId;
          final isPlaying = playingId == dhikr.id;
          final langCode = Localizations.localeOf(context).languageCode;
          final virtueText = dhikr.virtueFor(langCode);
          final sourceCitationText = dhikr.sourceCitationFor(langCode);
          final hasDetails =
              dhikr.hadithText != null ||
              virtueText != null ||
              sourceCitationText != null;
          final expanded = _expanded[index];

          return Card(
            child: InkWell(
              onTap: () => _tap(index),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (dhikr.audioUrl != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          icon: Icon(
                            isPlaying ? Icons.pause_circle : Icons.play_circle,
                          ),
                          color: Theme.of(context).colorScheme.primary,
                          onPressed: () => context.read<AudioService>().toggle(
                            dhikr.id,
                            dhikr.audioUrl!,
                          ),
                        ),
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
                          done ? l10n.doneLabel : l10n.itemsLeftLabel(remaining),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    if (hasDetails) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () => _toggleExpanded(index),
                          child: Text(
                            expanded ? l10n.showLessLabel : l10n.showMoreLabel,
                          ),
                        ),
                      ),
                      if (expanded) ...[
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
        },
      ),
    );
  }
}
