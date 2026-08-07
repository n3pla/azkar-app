import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/theme_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/azkar.dart';
import '../theme/badr.dart';
import '../theme/fonts.dart';
import '../utils/category_titles.dart';
import '../widgets/live_sky_background.dart';

/// The category index: every dhikr in the set rendered in full, so a set can
/// be read through and picked from rather than only stepped through one card
/// at a time. Pops with the chosen index for the reader to jump to.
class AzkarBrowseScreen extends StatelessWidget {
  final AzkarCategory category;
  final int currentIndex;
  final Set<int> completed;

  const AzkarBrowseScreen({
    super.key,
    required this.category,
    required this.currentIndex,
    this.completed = const {},
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.watch<ThemeController>().sky.accent;
    final langCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                  child: Row(
                    children: [
                      _RoundButton(
                        onTap: () => Navigator.of(context).maybePop(),
                        child: const Icon(
                          Icons.arrow_back,
                          size: 16,
                          color: Color(0xB8FFFFFF),
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              categoryDisplayTitle(l10n, category.id),
                              style: Badr.label(
                                size: 15,
                                weight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              l10n.azkarCountLabel(category.items.length),
                              style: Badr.eyebrow(
                                size: 10.5,
                                tracking: 0.1,
                                color: Colors.white.withValues(alpha: 0.42),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                    itemCount: category.items.length,
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _DhikrCard(
                        dhikr: category.items[i],
                        number: i + 1,
                        langCode: langCode,
                        accent: accent,
                        isCurrent: i == currentIndex,
                        isDone: completed.contains(i),
                        onTap: () => Navigator.of(context).pop(i),
                      ),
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

/// One dhikr, whole: nothing is truncated, so the set can be read here and the
/// card doubles as the picker.
class _DhikrCard extends StatelessWidget {
  final Dhikr dhikr;
  final int number;
  final String langCode;
  final Color accent;
  final bool isCurrent;
  final bool isDone;
  final VoidCallback onTap;

  const _DhikrCard({
    required this.dhikr,
    required this.number,
    required this.langCode,
    required this.accent,
    required this.isCurrent,
    required this.isDone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BadrGlass(
      radius: 22,
      blur: 16,
      padding: EdgeInsets.zero,
      fill: Colors.black.withValues(alpha: isCurrent ? 0.5 : 0.36),
      // The card you left the reader on keeps the accent border.
      active: isCurrent,
      accent: accent,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  dhikr.arabic,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: kArabicFontFamily,
                    fontSize: 20,
                    height: 2.0,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFF4F6F9),
                  ),
                ),
                if (langCode != 'ar') ...[
                  const SizedBox(height: 14),
                  Text(
                    dhikr.translationFor(langCode),
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.6,
                      fontWeight: FontWeight.w300,
                      color: Colors.white.withValues(alpha: 0.56),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.22),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),
            child: Row(
              children: [
                Text(
                  '$number',
                  style: Badr.eyebrow(
                    size: 11,
                    tracking: 0.1,
                    color: Colors.white.withValues(
                      alpha: isCurrent ? 0.75 : 0.34,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                if (dhikr.repeatCount > 1)
                  Text(
                    '× ${dhikr.repeatCount}',
                    style: Badr.eyebrow(
                      size: 11,
                      tracking: 0.1,
                      color: Colors.white.withValues(alpha: 0.42),
                    ),
                  ),
                const Spacer(),
                if (isDone)
                  Icon(Icons.check_circle, size: 16, color: accent)
                else
                  Icon(
                    Icons.arrow_forward,
                    size: 15,
                    color: Colors.white.withValues(alpha: 0.32),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;

  const _RoundButton({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 34,
      height: 34,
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
