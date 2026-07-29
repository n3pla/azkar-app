import 'package:flutter/material.dart';

import 'glow_card.dart';
import 'progress_ring.dart';

/// A category tile: accent icon, title, dhikr count, and an optional
/// progress ring -- replacing the old photographic arch-framed card (no
/// more bespoke marble art in the new design). A decorative circle outline
/// bleeds off one corner, per the design handoff's Categories/Home spec.
class CategoryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  /// 0..1 completion, or null to omit the ring (used in the Home preview).
  final double? progress;

  const CategoryCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final t = appTokensOf(context);
    final railOpacity = progress == null
        ? 0.12
        : progress! >= 1
        ? 0.9
        : progress! > 0
        ? 0.45
        : 0.12;

    return GestureDetector(
      onTap: onTap,
      child: ClipRect(
        child: Stack(
          children: [
            Positioned(
              right: -30,
              bottom: -30,
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: t.acc.withValues(alpha: 0.14)),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: t.tile,
                border: Border(
                  left: BorderSide(
                    color: t.acc.withValues(alpha: railOpacity),
                    width: 2,
                  ),
                  top: BorderSide(color: t.div),
                  right: BorderSide(color: t.div),
                  bottom: BorderSide(color: t.div),
                ),
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(icon, color: t.acc, size: 20),
                      if (progress != null)
                        ProgressRing(
                          progress: progress!,
                          size: 26,
                          strokeWidth: 3,
                          trackColor: t.text.withValues(alpha: 0.14),
                          color: t.acc,
                          glowColor: t.glow,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: t.text,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: t.muted),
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
