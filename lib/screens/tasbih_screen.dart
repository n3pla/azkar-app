import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/accent_theme.dart';
import '../widgets/glow_card.dart';
import '../widgets/progress_ring.dart';

const _phrases = [
  (arabic: 'سُبْحَانَ اللَّهِ', translit: 'SubḥanAllah'),
  (arabic: 'الْحَمْدُ لِلَّهِ', translit: 'Alhamdulillah'),
  (arabic: 'اللَّهُ أَكْبَرُ', translit: 'Allahu Akbar'),
];
const _targets = [33, 99, 100];

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  static const _countKey = 'tasbih_count';
  static const _targetIndexKey = 'tasbih_target_index';
  static const _phraseIndexKey = 'tasbih_phrase_index';

  int _count = 0;
  int _targetIndex = 1; // 99
  int _phraseIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _count = prefs.getInt(_countKey) ?? 0;
      _targetIndex = prefs.getInt(_targetIndexKey) ?? 1;
      _phraseIndex = prefs.getInt(_phraseIndexKey) ?? 0;
    });
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_countKey, _count);
    await prefs.setInt(_targetIndexKey, _targetIndex);
    await prefs.setInt(_phraseIndexKey, _phraseIndex);
  }

  void _increment() {
    HapticFeedback.mediumImpact();
    setState(() => _count++);
    _persist();
  }

  void _reset() {
    HapticFeedback.heavyImpact();
    setState(() => _count = 0);
    _persist();
  }

  void _cycleTarget() {
    setState(() {
      _targetIndex = (_targetIndex + 1) % _targets.length;
      _count = 0;
    });
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = appTokensOf(context);
    final target = _targets[_targetIndex];
    final phrase = _phrases[_phraseIndex];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tasbihCounterTitle)),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            _PhraseSegments(
              selected: _phraseIndex,
              tokens: t,
              onSelected: (i) {
                setState(() => _phraseIndex = i);
                _persist();
              },
            ),
            const SizedBox(height: 8),
            Text(
              phrase.translit,
              style: TextStyle(fontStyle: FontStyle.italic, color: t.acc),
            ),
            const Spacer(),
            GestureDetector(
              onTap: _increment,
              child: ProgressRing(
                progress: target == 0 ? 0 : (_count % target) / target,
                size: 268,
                strokeWidth: 6,
                trackColor: t.div,
                color: t.acc,
                glowColor: t.glow,
                center: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.acc.withValues(alpha: 0.18),
                    border: Border.all(color: t.acc),
                    boxShadow: [
                      BoxShadow(color: t.glow, blurRadius: 44),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$_count',
                        style: TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.w800,
                          color: t.text,
                          shadows: [Shadow(color: t.glow, blurRadius: 28)],
                        ),
                      ),
                      Text(
                        '$target · ${l10n.tasbihTapToCount}',
                        style: TextStyle(fontSize: 12.5, color: t.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _BeadStrip(count: _count, target: target, tokens: t),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _reset,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: t.div),
                        shape: const RoundedRectangleBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(l10n.resetTooltip, style: TextStyle(color: t.text)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _cycleTarget,
                      style: FilledButton.styleFrom(
                        backgroundColor: t.acc,
                        foregroundColor: t.onAcc,
                        shape: const RoundedRectangleBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text('${l10n.tasbihTargetLabel}: $target'),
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

class _PhraseSegments extends StatelessWidget {
  final int selected;
  final AppTokens tokens;
  final ValueChanged<int> onSelected;

  const _PhraseSegments({
    required this.selected,
    required this.tokens,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: List.generate(_phrases.length, (i) {
          final isSelected = i == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(i),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? tokens.acc : null,
                  border: Border.all(color: isSelected ? tokens.acc : tokens.div),
                ),
                alignment: Alignment.center,
                child: Text(
                  _phrases[i].arabic,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 15,
                    color: isSelected ? tokens.onAcc : tokens.text,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _BeadStrip extends StatelessWidget {
  final int count;
  final int target;
  final AppTokens tokens;

  const _BeadStrip({required this.count, required this.target, required this.tokens});

  @override
  Widget build(BuildContext context) {
    final progressed = target == 0 ? 0 : ((count % target) / target * 9).floor();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(9, (i) {
        final filled = i < progressed;
        return Container(
          width: 7,
          height: 7,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? tokens.acc : tokens.div,
          ),
        );
      }),
    );
  }
}
