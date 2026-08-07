import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/theme_controller.dart';
import '../data/hadith_store.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/hadith.dart';
import '../theme/accent_theme.dart';
import '../theme/badr.dart';
import '../theme/fonts.dart';
import '../widgets/glow_card.dart';
import '../widgets/live_sky_background.dart';

/// The hadiths of one sub-chapter.
class HadithListScreen extends StatefulWidget {
  final HadithStore store;
  final HadithSubchapter subchapter;

  const HadithListScreen({
    super.key,
    required this.store,
    required this.subchapter,
  });

  @override
  State<HadithListScreen> createState() => _HadithListScreenState();
}

class _HadithListScreenState extends State<HadithListScreen> {
  late final Future<List<Hadith>> _hadithsFuture = widget.store.hadiths(
    widget.subchapter.id,
  );

  @override
  Widget build(BuildContext context) {
    final t = withAccent(
      appTokensOf(context),
      context.watch<ThemeController>().sky.accent,
    );
    final sub = widget.subchapter;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          sub.displayTitle,
          textDirection: sub.displayIsArabic
              ? TextDirection.rtl
              : TextDirection.ltr,
          style: const TextStyle(fontSize: 15),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          SafeArea(
            child: FutureBuilder<List<Hadith>>(
              future: _hadithsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                final hadiths = snapshot.data ?? const [];
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: hadiths.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => HadithCard(
                    hadith: hadiths[index],
                    store: widget.store,
                    accent: t.acc,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// One hadith: number, Arabic, English, grade, reference, and its explanations
/// on demand. Shared with the search results list.
class HadithCard extends StatefulWidget {
  final Hadith hadith;
  final HadithStore store;
  final Color accent;

  /// Replaces [Hadith.english] when the reader's language has one -- the
  /// machine-translated duas. Null everywhere else.
  final String? translationOverride;

  const HadithCard({
    super.key,
    required this.hadith,
    required this.store,
    required this.accent,
    this.translationOverride,
  });

  @override
  State<HadithCard> createState() => _HadithCardState();
}

class _HadithCardState extends State<HadithCard> {
  bool _explanationOpen = false;
  Future<List<Wazaha>>? _wazahat;

  void _toggleExplanation() {
    setState(() {
      _explanationOpen = !_explanationOpen;
      // Joins on hadith_number, not the displayed number -- they differ in
      // several collections.
      _wazahat ??= widget.store.wazahat(widget.hadith.hadithNumber);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hadith = widget.hadith;
    final translation = widget.translationOverride ?? hadith.english;

    return BadrGlass(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l10n.hadithNumberLabel(hadith.number),
                style: Badr.eyebrow(size: 10),
              ),
              const Spacer(),
              if (hadith.hadithNumber.isNotEmpty)
                InkWell(
                  onTap: _toggleExplanation,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      _explanationOpen
                          ? Icons.notes
                          : Icons.notes_outlined,
                      size: 17,
                      color: _explanationOpen
                          ? widget.accent
                          : Badr.textTertiary,
                    ),
                  ),
                ),
            ],
          ),
          if (hadith.arabic.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              hadith.arabic,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: kArabicFontFamily,
                fontSize: 19,
                height: 1.9,
              ),
            ),
          ],
          // Its own block, italic and dimmer -- it used to run into the
          // translation behind a row of dashes.
          if (hadith.transliteration.isNotEmpty) ...[
            const SizedBox(height: 11),
            Text(
              hadith.transliteration,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.6,
                fontStyle: FontStyle.italic,
                color: Badr.textTertiary,
              ),
            ),
          ],
          if (translation.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              translation,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.55,
                color: Badr.textSecondary,
              ),
            ),
          ],
          if (hadith.grades.isNotEmpty || hadith.reference.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final grade in hadith.grades)
                  _Chip(text: grade, color: widget.accent),
                if (hadith.reference.isNotEmpty)
                  Text(
                    '${l10n.hadithReferenceLabel}: ${hadith.reference}',
                    style: Badr.sub(size: 10.5),
                  ),
              ],
            ),
          ],
          if (_explanationOpen) _buildExplanation(l10n),
        ],
      ),
    );
  }

  Widget _buildExplanation(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: FutureBuilder<List<Wazaha>>(
      future: _wazahat,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        final notes = snapshot.data ?? const [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Divider(color: Badr.hairline),
            Text(
              l10n.hadithExplanationLabel.toUpperCase(),
              style: Badr.eyebrow(size: 9.5),
            ),
            const SizedBox(height: 6),
            if (notes.isEmpty)
              Text(l10n.hadithSearchNoResults, style: Badr.sub())
            else
              for (final note in notes) ...[
                if (note.title.isNotEmpty)
                  Text(note.title, style: Badr.label(size: 12.5)),
                Text(
                  note.text,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.55,
                    color: Badr.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
              ],
          ],
        );
      },
    ),
  );
}

class _Chip extends StatelessWidget {
  final String text;
  final Color color;

  const _Chip({required this.text, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(text, style: Badr.sub(size: 10.5, color: color)),
  );
}
