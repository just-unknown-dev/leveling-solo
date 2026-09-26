import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/theme/app_tokens.dart';
import '../../l10n/l10n.dart';
import 'rank_gem.dart';

export 'rank_gem.dart' show RankChip, RankGem;

extension PlayerRankUi on PlayerRank {
  String get title => switch (this) {
    PlayerRank.e => L10n.current.rankAwakened,
    PlayerRank.d => L10n.current.rankSeeker,
    PlayerRank.c => L10n.current.rankAdept,
    PlayerRank.b => L10n.current.rankVeteran,
    PlayerRank.a => L10n.current.rankElite,
    PlayerRank.s => L10n.current.rankSovereign,
  };

  /// Legacy constant accent (the Day gem stroke); prefer [colorIn].
  Color get color => AppTokens.day.gem(this).stroke;

  /// The rank's accent colour in the active theme (`context.tokens`).
  Color colorIn(AppTokens tokens) => tokens.gem(this).stroke;
}

/// The player's rank letter and title for [level], e.g. "C · Adept".
/// With [showNext], adds the level needed for the next rank.
///
/// Kept for older call sites; it is a [RankChip].
class RankBadge extends StatelessWidget {
  const RankBadge({super.key, required this.level, this.showNext = false});

  final int level;
  final bool showNext;

  @override
  Widget build(BuildContext context) =>
      RankChip(level: level, showNext: showNext);
}
