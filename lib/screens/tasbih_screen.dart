import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/fonts.dart';
import '../widgets/bead_string.dart';

/// The three dhikr of the tasbih after prayer, and their targets.
///
/// "La ilaha illallah" is deliberately not here: at 100 beads the string is a
/// hairline of dots rather than a misbaha, and nothing about that reads well
/// at phone size.
const _dhikr = [
  (arabic: 'سُبْحَانَ اللَّهِ', translit: 'Subhanallah', target: 33),
  (arabic: 'الْحَمْدُ لِلَّهِ', translit: 'Alhamdulillah', target: 33),
  (arabic: 'اللَّهُ أَكْبَرُ', translit: 'Allahu Akbar', target: 34),
];

const _roundsPerSet = 3;

/// The Badr Lite tasbih: a full-screen takeover with its own dark backdrop
/// (deliberately *not* the live sky), a bead string running down the screen,
/// and tap-anywhere counting. Port of the prototype's `isTasbih` screen.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  static const _countKey = 'tasbih_count';
  static const _phraseIndexKey = 'tasbih_phrase_index';
  static const _roundKey = 'tasbih_round';
  static const _beadDesignKey = 'tasbih_bead_design';

  int _count = 0;
  int _phraseIndex = 0;
  int _round = 1;
  BeadDesign _design = BeadDesign.dots;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final storedDesign = prefs.getString(_beadDesignKey);
    setState(() {
      _phraseIndex = (prefs.getInt(_phraseIndexKey) ?? 0).clamp(0, _dhikr.length - 1);
      _count = prefs.getInt(_countKey) ?? 0;
      _round = (prefs.getInt(_roundKey) ?? 1).clamp(1, _roundsPerSet);
      if (storedDesign != null) {
        _design = BeadDesign.values.firstWhere(
          (d) => d.name == storedDesign,
          orElse: () => BeadDesign.dots,
        );
      }
      // A stored count from a longer dhikr must not overflow a shorter one.
      _count = _count.clamp(0, _dhikr[_phraseIndex].target - 1);
    });
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_countKey, _count);
    await prefs.setInt(_phraseIndexKey, _phraseIndex);
    await prefs.setInt(_roundKey, _round);
    await prefs.setString(_beadDesignKey, _design.name);
  }

  void _tap() {
    final target = _dhikr[_phraseIndex].target;
    setState(() {
      final next = _count + 1;
      if (next >= target) {
        // Round complete: a distinct triple-buzz, then start the next round.
        HapticFeedback.heavyImpact();
        _count = 0;
        _round = _round >= _roundsPerSet ? 1 : _round + 1;
      } else {
        HapticFeedback.selectionClick();
        _count = next;
      }
    });
    _persist();
  }

  void _reset() {
    HapticFeedback.mediumImpact();
    setState(() {
      _count = 0;
      _round = 1;
    });
    _persist();
  }

  void _cycleDesign() {
    setState(() {
      _design = BeadDesign.values[(_design.index + 1) % BeadDesign.values.length];
    });
    _persist();
  }

  /// Tapping the dhikr itself moves to the next one -- the prototype selects
  /// it elsewhere, but the screen still needs a way to change it.
  void _cycleDhikr() {
    setState(() {
      _phraseIndex = (_phraseIndex + 1) % _dhikr.length;
      _count = 0;
      _round = 1;
    });
    _persist();
  }

  String _designLabel(AppLocalizations l10n) => switch (_design) {
    BeadDesign.dots => l10n.beadDots,
    BeadDesign.rings => l10n.beadRings,
    BeadDesign.pearls => l10n.beadPearls,
    BeadDesign.bars => l10n.beadBars,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dhikr = _dhikr[_phraseIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF060607),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // The tasbih's own backdrop: a soft dome of light at the top of
            // an otherwise near-black screen.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -1.16),
                  radius: 1.2,
                  stops: [0, 0.52, 1],
                  colors: [Color(0xFF141519), Color(0xFF0A0A0C), Color(0xFF060607)],
                ),
              ),
            ),
            Positioned.fill(
              child: BeadString(
                target: dhikr.target,
                count: _count,
                design: _design,
              ),
            ),
            SafeArea(
              child: Stack(
                children: [
                  Positioned(
                    top: 30,
                    left: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _cycleDhikr,
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        children: [
                          Text(
                            l10n.tasbihTapAnywhere.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 4.2,
                              color: Colors.white.withValues(alpha: 0.34),
                            ),
                          ),
                          const SizedBox(height: 13),
                          Text(
                            dhikr.arabic,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: kArabicFontFamily,
                              fontSize: 26,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFFEEF1F4),
                              shadows: [
                                Shadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 26),
                              ],
                            ),
                          ),
                          const SizedBox(height: 13),
                          Text(
                            dhikr.translit.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1.6,
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // After the dhikr block on purpose: that block is opaque and
                  // full-width and starts at y=30, so painted last it used to
                  // swallow all but the top 8px of this button and the back
                  // arrow simply cycled the dhikr instead of popping.
                  PositionedDirectional(
                    top: 14,
                    start: 12,
                    child: _CircleButton(
                      size: 36,
                      // 44px minimum touch target, kept visually 36.
                      padding: const EdgeInsets.all(4),
                      onTap: () => Navigator.of(context).maybePop(),
                      child: const Icon(Icons.arrow_back, size: 17, color: Color(0xB3FFFFFF)),
                    ),
                  ),
                  PositionedDirectional(
                    start: 28,
                    bottom: 150,
                    child: Text(
                      '$_count',
                      style: const TextStyle(
                        fontSize: 88,
                        height: 0.82,
                        fontWeight: FontWeight.w200,
                        letterSpacing: -4,
                        color: Color(0xFFF4F5F7),
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    end: 24,
                    bottom: 158,
                    child: GestureDetector(
                      onTap: _cycleDesign,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: Colors.black.withValues(alpha: 0.34),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                        ),
                        child: Text(
                          _designLabel(l10n).toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.4,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 22,
                    end: 22,
                    bottom: 26,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        color: Colors.black.withValues(alpha: 0.34),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.11)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.tasbihRoundLabel(_round, _roundsPerSet),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    height: 1.1,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFFF0F1F3),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.tasbihVibrationHint,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    height: 1.25,
                                    fontWeight: FontWeight.w300,
                                    color: Colors.white.withValues(alpha: 0.4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          _CircleButton(
                            size: 42,
                            fill: Colors.white.withValues(alpha: 0.06),
                            onTap: _reset,
                            tooltip: l10n.resetTooltip,
                            child: const Icon(Icons.refresh, size: 18, color: Color(0x9EFFFFFF)),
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
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final double size;
  final Widget child;
  final VoidCallback onTap;
  final Color? fill;
  final String? tooltip;

  /// Invisible margin around the circle, so a small control can still carry a
  /// full-size touch target.
  final EdgeInsets padding;

  const _CircleButton({
    required this.size,
    required this.child,
    required this.onTap,
    this.fill,
    this.tooltip,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      onTap: onTap,
      // opaque, not deferToChild: the circle is drawn by a decoration, which
      // does not hit-test, so without this only a tap landing exactly on the
      // icon glyph counted.
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: padding,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fill ?? Colors.black.withValues(alpha: 0.3),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: child,
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
