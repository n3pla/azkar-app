import '../theme/fonts.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/quran_bookmarks_controller.dart';
import '../controllers/quran_settings_controller.dart';
import '../controllers/theme_controller.dart';
import '../data/quran_words.dart';
import '../data/reciters.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/quran.dart';
import '../services/qul_recitation_service.dart';
import '../services/quran_audio_service.dart';
import '../services/quran_service.dart';
import '../theme/accent_theme.dart';
import '../theme/badr.dart';
import '../utils/search_text.dart';
import '../utils/tajweed.dart';
import '../widgets/ayah_words.dart';
import '../widgets/glow_card.dart';
import '../widgets/live_sky_background.dart';
import '../widgets/tajweed_legend.dart';

/// Reads a single surah: Uthmani Arabic text, English translation, per-ayah
/// playback, and bookmarking. Records the last-viewed ayah as the reading
/// position so the surah list can offer a "continue reading" shortcut.
class QuranReaderScreen extends StatefulWidget {
  final Surah surah;
  final int? initialVerseNumber;

  const QuranReaderScreen({
    super.key,
    required this.surah,
    this.initialVerseNumber,
  });

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  late Future<List<Ayah>> _ayahsFuture;
  late Future<Map<int, List<QuranWord>>> _wordsFuture;
  final _scrollController = ScrollController();
  final _itemKeys = <int, GlobalKey>{};

  /// Recitation timings for the surah, loaded on the first play tap so opening
  /// a surah to read costs no network. Keyed by the reciter it was loaded for
  /// so changing reciter reloads instead of replaying the old one.
  int? _recitationLoadedFor;
  Future<Map<String, AyahRecitation>>? _recitationFuture;

  /// The translation the loaded verses were fetched for, so switching
  /// translation reloads them instead of showing the previous language.
  int? _translationLoadedFor;

  @override
  void initState() {
    super.initState();
    _wordsFuture = QuranWords.forSurah(widget.surah.number);
    // "Last read" is approximated as "opened this surah at this ayah" --
    // good enough for a "continue reading" shortcut without wiring up a
    // full viewport-visibility scroll listener.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<QuranBookmarksController>().setLastRead(
          widget.surah.number,
          widget.initialVerseNumber ?? 1,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Loads (once per reciter) the surah's audio URLs and word timings.
  Future<Map<String, AyahRecitation>> _loadRecitation(int recitationId) {
    if (_recitationLoadedFor != recitationId) {
      _recitationLoadedFor = recitationId;
      _recitationFuture = QulRecitationService().loadSurah(
        recitationId,
        widget.surah.number,
        widget.surah.versesCount,
      );
    }
    return _recitationFuture!;
  }

  Future<void> _togglePlay(List<Ayah> ayahs, int index) async {
    final audio = context.read<QuranAudioService>();
    if (audio.playingVerseKey == ayahs[index].verseKey) {
      await audio.stop();
      return;
    }
    final settings = context.read<QuranSettingsController>();
    try {
      final recitation = await _loadRecitation(settings.recitationId);
      if (!mounted) return;
      await audio.playFrom(ayahs, index, recitation);
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.quranRecitationLoadErrorMessage)),
      );
    }
  }

  void _maybeJumpToInitialVerse() {
    final target = widget.initialVerseNumber;
    if (target == null) return;
    final key = _itemKeys[target];
    final context = key?.currentContext;
    if (context == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 300),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = withAccent(
      appTokensOf(context),
      context.watch<ThemeController>().sky.accent,
    );
    final settings = context.watch<QuranSettingsController>();

    // First build, or the reader changed translation: fetch (or read from the
    // per-translation cache). Assigning here rather than in initState is what
    // makes switching language reload the open surah.
    if (_translationLoadedFor != settings.translationId) {
      _translationLoadedFor = settings.translationId;
      _ayahsFuture = QuranService(
        translationId: settings.translationId,
      ).getAyahs(widget.surah.number);
    }

    // Reciter changed while this surah was open: the playing audio belongs to
    // the previous reciter, so stop rather than finish the surah in their voice.
    if (_recitationLoadedFor != null &&
        _recitationLoadedFor != settings.recitationId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<QuranAudioService>().stop();
      });
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.surah.nameSimple, style: const TextStyle(fontSize: 16)),
            Text(
              widget.surah.nameArabic,
              textDirection: TextDirection.rtl,
              style: TextStyle(fontFamily: kArabicFontFamily, fontSize: 13),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.quranTypographyTooltip,
            icon: const Icon(Icons.text_fields),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              backgroundColor: const Color(0xFF0B0C10),
              showDragHandle: true,
              isScrollControlled: true,
              builder: (_) => const _TypographySheet(),
            ),
          ),
          IconButton(
            tooltip: l10n.quranTajweedTooltip,
            icon: Icon(
              settings.tajweed ? Icons.palette : Icons.palette_outlined,
            ),
            color: settings.tajweed ? t.acc : null,
            onPressed: () => context.read<QuranSettingsController>().setTajweed(
              !settings.tajweed,
            ),
          ),
          // The key to the colours belongs with the colours, not in Settings:
          // it only means anything while a coloured verse is on screen.
          if (settings.tajweed)
            IconButton(
              tooltip: l10n.quranTajweedLegendTooltip,
              icon: const Icon(Icons.info_outline),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                backgroundColor: const Color(0xFF0B0C10),
                showDragHandle: true,
                isScrollControlled: true,
                builder: (_) => const _TajweedLegendSheet(),
              ),
            ),
          IconButton(
            tooltip: l10n.quranWordByWordTooltip,
            icon: Icon(
              settings.wordByWord
                  ? Icons.translate
                  : Icons.translate_outlined,
            ),
            color: settings.wordByWord ? t.acc : null,
            onPressed: () => context
                .read<QuranSettingsController>()
                .setWordByWord(!settings.wordByWord),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          SafeArea(
            child: FutureBuilder<List<Ayah>>(
              future: _ayahsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.quranLoadErrorMessage,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: () => setState(
                              () => _ayahsFuture = QuranService(
                                translationId: settings.translationId,
                              ).getAyahs(widget.surah.number),
                            ),
                            child: Text(l10n.retryLabel),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final ayahs = snapshot.data!;
                for (final ayah in ayahs) {
                  _itemKeys.putIfAbsent(ayah.verseNumber, () => GlobalKey());
                }
                _maybeJumpToInitialVerse();

                // Words come from a bundled asset, so this resolves in a frame
                // or two; an empty map just means AyahWords draws plain text.
                return FutureBuilder<Map<int, List<QuranWord>>>(
                  future: _wordsFuture,
                  builder: (context, wordsSnapshot) {
                    final words = wordsSnapshot.data ?? const {};
                    return ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      itemCount: ayahs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => KeyedSubtree(
                        key: _itemKeys[ayahs[index].verseNumber],
                        child: _AyahCard(
                          ayah: ayahs[index],
                          ayahs: ayahs,
                          index: index,
                          tokens: t,
                          words: words[ayahs[index].verseNumber] ?? const [],
                          onTogglePlay: () => _togglePlay(ayahs, index),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AyahCard extends StatefulWidget {
  final Ayah ayah;
  final List<Ayah> ayahs;
  final int index;
  final AppTokens tokens;
  final List<QuranWord> words;
  final VoidCallback onTogglePlay;

  const _AyahCard({
    required this.ayah,
    required this.ayahs,
    required this.index,
    required this.tokens,
    required this.words,
    required this.onTogglePlay,
  });

  @override
  State<_AyahCard> createState() => _AyahCardState();
}

class _AyahCardState extends State<_AyahCard> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = widget.tokens;
    final ayah = widget.ayah;
    final audio = context.watch<QuranAudioService>();
    final bookmarks = context.watch<QuranBookmarksController>();
    final settings = context.watch<QuranSettingsController>();
    final isPlaying = audio.playingVerseKey == ayah.verseKey;
    final isBookmarked = bookmarks.isBookmarked(ayah.verseKey);

    // Only the playing card listens to position ticks, so a highlight change
    // rebuilds one card rather than the whole list.
    final arabic = isPlaying && settings.highlightWords
        ? ValueListenableBuilder<WordSegment?>(
            valueListenable: audio.playingSegment,
            builder: (_, segment, _) => _buildArabic(settings, segment),
          )
        : _buildArabic(settings, null);

    return GlowCard(
      active: isPlaying,
      glass: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                ayah.verseKey,
                style: TextStyle(fontSize: 10.5, color: t.muted),
              ),
              const Spacer(),
              IconButton(
                tooltip: isPlaying
                    ? l10n.quranPauseAyahTooltip
                    : l10n.quranPlayAyahTooltip,
                icon: Icon(
                  isPlaying ? Icons.pause_circle : Icons.play_circle_outline,
                ),
                color: t.acc,
                onPressed: widget.onTogglePlay,
              ),
              IconButton(
                tooltip: l10n.quranBookmarkAyahTooltip,
                icon: Icon(
                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                ),
                color: isBookmarked ? t.acc : t.muted,
                onPressed: () => context
                    .read<QuranBookmarksController>()
                    .toggle(ayah.verseKey),
              ),
            ],
          ),
          arabic,
          const SizedBox(height: 10),
          Text(
            ayah.translation,
            // Urdu, Persian and the rest read the other way; the language is
            // whatever the reader picked, so the direction has to follow it.
            textDirection: settings.translationRtl
                ? TextDirection.rtl
                : TextDirection.ltr,
            textAlign: settings.translationRtl
                ? TextAlign.right
                : TextAlign.left,
            // Tracks the Arabic scale: a reader who needs bigger script needs
            // the translation bigger too.
            style: TextStyle(
              fontSize: 13 * settings.arabicScale.clamp(1.0, 1.6),
              color: t.muted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArabic(QuranSettingsController settings, WordSegment? segment) =>
      AyahWords(
        words: widget.words,
        fallbackText: widget.ayah.textUthmani,
        highlight: segment,
        showGloss: settings.wordByWord,
        tajweed: settings.tajweed,
        accent: widget.tokens.acc,
        mutedColor: widget.tokens.muted,
        fontFamily: settings.arabicFont.family,
        fontSize: settings.arabicSize,
      );
}

/// The tajweed colour key, plus the one sentence that stops the colours
/// looking wrong: a rule paints every letter it acts on, so an ikhfa that
/// starts on a nūn carries into the first letter of the next word.
class _TajweedLegendSheet extends StatelessWidget {
  const _TajweedLegendSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.watch<QuranSettingsController>();
    final t = withAccent(
      appTokensOf(context),
      context.watch<ThemeController>().sky.accent,
    );

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Text(
              l10n.quranTajweedLegendTitle.toUpperCase(),
              style: Badr.eyebrow(size: 11, tracking: 0.14),
            ),
            const SizedBox(height: 12),
            // Which code the colours follow. The mushaf one is the default
            // because it is what quran.com and a printed tajweed mushaf show;
            // the QUL one tells the rules apart by hue, which is easier to
            // study from.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final palette in TajweedPalette.values)
                  BadrGlass(
                    radius: 13,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    active: settings.tajweedPalette == palette,
                    accent: t.acc,
                    onTap: () => context
                        .read<QuranSettingsController>()
                        .setTajweedPalette(palette),
                    child: Text(
                      palette == TajweedPalette.mushaf
                          ? l10n.quranPaletteMushaf
                          : l10n.quranPaletteQul,
                      style: Badr.label(
                        size: 12.5,
                        color: settings.tajweedPalette == palette
                            ? Colors.white
                            : Badr.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TajweedLegend(tokens: t),
            const SizedBox(height: 14),
            Text(
              l10n.quranTajweedLegendNote,
              style: TextStyle(fontSize: 11.5, height: 1.5, color: t.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reader typography: which Arabic face, and how big. Sits in a sheet rather
/// than the settings screen because it is judged by eye against the verse
/// behind it -- the sheet leaves the text visible while it changes.
class _TypographySheet extends StatelessWidget {
  const _TypographySheet();

  static const _sample = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.watch<QuranSettingsController>();
    final accent = context.watch<ThemeController>().sky.accent;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.quranTypographyTitle.toUpperCase(),
              style: Badr.eyebrow(size: 11, tracking: 0.14),
            ),
            const SizedBox(height: 14),
            // Live sample at the exact face and size being chosen.
            BadrGlass(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Text(
                _sample,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: settings.arabicFont.family,
                  fontSize: settings.arabicSize,
                  height: 1.9,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(l10n.quranFontLabel.toUpperCase(), style: Badr.eyebrow()),
            const SizedBox(height: 9),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final font in QuranArabicFont.values)
                  BadrGlass(
                    radius: 13,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    active: settings.arabicFont == font,
                    accent: accent,
                    onTap: () => context
                        .read<QuranSettingsController>()
                        .setArabicFont(font),
                    child: Text(
                      font.label,
                      style: Badr.label(
                        size: 12.5,
                        color: settings.arabicFont == font
                            ? Colors.white
                            : Badr.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(l10n.quranFontSizeLabel.toUpperCase(),
                    style: Badr.eyebrow()),
                const Spacer(),
                Text(
                  '${(settings.arabicScale * 100).round()}%',
                  style: Badr.sub(size: 11),
                ),
              ],
            ),
            Slider(
              value: settings.arabicScale,
              min: QuranSettingsController.minScale,
              max: QuranSettingsController.maxScale,
              divisions: 15,
              activeColor: accent,
              onChanged: (v) =>
                  context.read<QuranSettingsController>().setArabicScale(v),
            ),
            const SizedBox(height: 6),
            const _TranslationRow(),
            const SizedBox(height: 8),
            // The reciter belongs here rather than only in Settings: whose
            // voice reads this surah is the same kind of choice as which
            // script it is set in, made at the same moment.
            const _ReciterRow(),
            const SizedBox(height: 8),
            _HighlightRow(accent: accent),
            const SizedBox(height: 8),
            Text(
              l10n.quranHighlightAccuracyNote,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.45,
                color: Badr.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Word highlighting on or off, next to the reciter it depends on.
class _HighlightRow extends StatelessWidget {
  final Color accent;

  const _HighlightRow({required this.accent});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.watch<QuranSettingsController>();

    return BadrGlass(
      radius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: Row(
        children: [
          Icon(Icons.format_color_text, size: 16, color: Badr.textTertiary),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              l10n.quranHighlightWordsLabel.toUpperCase(),
              style: Badr.eyebrow(size: 10),
            ),
          ),
          Switch(
            value: settings.highlightWords,
            activeThumbColor: accent,
            onChanged: (v) =>
                context.read<QuranSettingsController>().setHighlightWords(v),
          ),
        ],
      ),
    );
  }
}

/// Which translation the verses are read in. The catalogue comes from
/// api.quran.com and is cached, so the picker opens offline after the first
/// time and the choice itself survives with no connection at all.
class _TranslationRow extends StatefulWidget {
  const _TranslationRow();

  @override
  State<_TranslationRow> createState() => _TranslationRowState();
}

class _TranslationRowState extends State<_TranslationRow> {
  Future<void> _pick() async {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.read<ThemeController>().sky.accent;
    final List<TranslationResource> all;
    try {
      all = await const QuranService().getTranslations();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.quranTranslationLoadErrorMessage)),
      );
      return;
    }
    if (!mounted) return;

    // Language first, then translator: 126 entries is far past scanning, so
    // the sheet carries its own filter.
    all.sort((a, b) {
      final byLanguage = a.languageName.compareTo(b.languageName);
      return byLanguage != 0 ? byLanguage : a.label.compareTo(b.label);
    });

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0B0C10),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => _TranslationSheet(all: all, accent: accent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.watch<ThemeController>().sky.accent;
    final settings = context.watch<QuranSettingsController>();

    return BadrGlass(
      radius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      onTap: _pick,
      child: Row(
        children: [
          Icon(Icons.translate, size: 16, color: Badr.textTertiary),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              l10n.quranTranslationLabel.toUpperCase(),
              style: Badr.eyebrow(size: 10),
            ),
          ),
          Flexible(
            child: Text(
              settings.translationLabel,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Badr.label(size: 12.5, color: accent),
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right, size: 16, color: Badr.textTertiary),
        ],
      ),
    );
  }
}

class _TranslationSheet extends StatefulWidget {
  final List<TranslationResource> all;
  final Color accent;

  const _TranslationSheet({required this.all, required this.accent});

  @override
  State<_TranslationSheet> createState() => _TranslationSheetState();
}

class _TranslationSheetState extends State<_TranslationSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = context.watch<QuranSettingsController>().translationId;
    final shown = _query.trim().isEmpty
        ? widget.all
        : [
            for (final t in widget.all)
              if (matchesAllWords('${t.languageName} ${t.label}', _query)) t,
          ];

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: TextField(
                autofocus: false,
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(fontSize: 13, color: Colors.white),
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(Icons.search, size: 17),
                  hintText: l10n.quranTranslationSearchHint,
                  hintStyle: Badr.sub(size: 13),
                  filled: true,
                  fillColor: Colors.black.withValues(alpha: 0.25),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Badr.glassBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Badr.glassBorder),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                itemCount: shown.length,
                itemBuilder: (_, i) {
                  final translation = shown[i];
                  final selected = translation.id == current;
                  return InkWell(
                    onTap: () {
                      context.read<QuranSettingsController>().setTranslation(
                        translation.id,
                        translation.label,
                        rtl: translation.isRtl,
                      );
                      Navigator.of(context).pop();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              translation.label,
                              style: Badr.label(
                                size: 13.5,
                                color: selected
                                    ? Colors.white
                                    : Badr.textSecondary,
                              ),
                            ),
                          ),
                          if (selected)
                            Icon(Icons.check, size: 16, color: widget.accent),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Current reciter, tapping opens the list. Loads the reciter names lazily --
/// the sheet is useful for font and size before this ever resolves.
class _ReciterRow extends StatefulWidget {
  const _ReciterRow();

  @override
  State<_ReciterRow> createState() => _ReciterRowState();
}

class _ReciterRowState extends State<_ReciterRow> {
  late final Future<List<Reciter>> _reciters = loadReciters();

  Future<void> _pick(List<Reciter> reciters, int current) async {
    final accent = context.read<ThemeController>().sky.accent;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0B0C10),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          // Half the screen: the list runs to dozens of reciters, and a sheet
          // that covers the verse defeats the point of choosing here.
          height: MediaQuery.of(sheetContext).size.height * 0.55,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            itemCount: reciters.length,
            itemBuilder: (_, i) {
              final reciter = reciters[i];
              final selected = reciter.id == current;
              return InkWell(
                onTap: () {
                  context.read<QuranSettingsController>().setRecitationId(
                    reciter.id,
                  );
                  Navigator.of(sheetContext).pop();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          reciter.name,
                          style: Badr.label(
                            size: 13.5,
                            color: selected
                                ? Colors.white
                                : Badr.textSecondary,
                          ),
                        ),
                      ),
                      if (selected)
                        Icon(Icons.check, size: 16, color: accent),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.watch<ThemeController>().sky.accent;
    final current = context.watch<QuranSettingsController>().recitationId;

    return FutureBuilder<List<Reciter>>(
      future: _reciters,
      builder: (context, snapshot) {
        final reciters = snapshot.data ?? const <Reciter>[];
        final name = reciters
            .where((r) => r.id == current)
            .firstOrNull
            ?.name;
        return BadrGlass(
          radius: 14,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          onTap: reciters.isEmpty ? null : () => _pick(reciters, current),
          child: Row(
            children: [
              Icon(
                Icons.graphic_eq,
                size: 16,
                color: Badr.textTertiary,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  l10n.settingsReciterLabel.toUpperCase(),
                  style: Badr.eyebrow(size: 10),
                ),
              ),
              Text(
                name ?? '…',
                style: Badr.label(size: 12.5, color: accent),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right, size: 16, color: Badr.textTertiary),
            ],
          ),
        );
      },
    );
  }
}
