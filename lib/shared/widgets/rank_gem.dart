import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_typography.dart';
import '../../l10n/l10n.dart';
import 'art/gem_art.dart';
import 'pixel_art.dart';
import 'rank_badge.dart';

/// The player's rank as a pixel gem that gets a finer cut every rank: raw
/// quartz at E, a crowned diamond at S. The letter rides on a small tab and,
/// in Night, the gem glows in its colour.
class RankGem extends StatelessWidget {
  const RankGem({
    super.key,
    required this.rank,
    this.size = 64,
    this.showLetter = true,
    this.ring,
  });

  final PlayerRank rank;

  /// Multiples of 16 keep every cell on whole pixels.
  final double size;

  /// Shows the rank letter on a tab at the bottom right (from 32 px up).
  final bool showLetter;

  /// Colour of the gap around the tab: the colour behind the gem.
  /// Defaults to the surface colour.
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final art = GemArt.of(rank);
    final tab = (size * 0.34).roundToDouble().clamp(12.0, 48.0);
    return Semantics(
      label: context.l10n.appRankGemLabel(rank.letter),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (t.isNight && size >= 32)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: art.glow,
                        blurRadius: size / 4,
                        spreadRadius: -size / 6,
                      ),
                    ],
                  ),
                ),
              ),
            CustomPaint(
              size: Size.square(size),
              painter: PixelGridPainter(art.rows, art.colors),
            ),
            if (showLetter && size >= 32)
              Positioned(
                right: -tab * 0.12,
                bottom: -tab * 0.12,
                child: Container(
                  width: tab,
                  height: tab,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: art.colors['B'],
                    borderRadius: BorderRadius.circular(tab * 0.3),
                    border: Border.all(color: ring ?? t.surface, width: 2),
                  ),
                  child: Text(
                    rank.letter,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontFamily: AppTypography.display,
                      fontWeight: FontWeight.w700,
                      fontSize: tab * 0.52,
                      height: 1,
                      color: AppTokens.night.bg,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The rank for [level] as a small tinted pill, e.g. "C-rank · Adept".
/// With [showNext], adds the level needed for the next rank.
class RankChip extends StatelessWidget {
  const RankChip({super.key, required this.level, this.showNext = false});

  final int level;
  final bool showNext;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final rank = PlayerRank.forLevel(level);
    final gem = t.gem(rank);
    final next = rank.next;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: gem.fill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: gem.stroke.withValues(alpha: 0.55)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            child: Text(
              context.l10n.rankBadgeLabel(rank.letter, rank.title),
              style: text.labelMedium!.copyWith(
                color: gem.letter,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        if (showNext && next != null)
          Text(
            context.l10n.rankNextAt(next.letter, next.minLevel),
            style: text.bodySmall!.copyWith(color: t.muted),
          ),
      ],
    );
  }
}
