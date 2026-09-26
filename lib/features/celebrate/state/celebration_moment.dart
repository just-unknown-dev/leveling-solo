import 'package:leveling_core/leveling_core.dart';

/// A level gain worth celebrating: one per burst of levels, however many
/// levels it covers.
sealed class CelebrationMoment {
  const CelebrationMoment({required this.fromLevel, required this.toLevel})
    : assert(toLevel > fromLevel);

  /// The moment for going from [fromLevel] to [toLevel]: a rank-up when the
  /// rank changed, otherwise a level-up.
  factory CelebrationMoment.between(int fromLevel, int toLevel) =>
      PlayerRank.forLevel(fromLevel) == PlayerRank.forLevel(toLevel)
      ? LevelUpMoment(fromLevel: fromLevel, toLevel: toLevel)
      : RankUpMoment(fromLevel: fromLevel, toLevel: toLevel);

  /// The last level already celebrated.
  final int fromLevel;

  /// The level reached.
  final int toLevel;

  PlayerRank get fromRank => PlayerRank.forLevel(fromLevel);
  PlayerRank get toRank => PlayerRank.forLevel(toLevel);

  PipLook get lookBefore => PipLook.forLevel(fromLevel);
  PipLook get lookAfter => PipLook.forLevel(toLevel);

  /// How Pip changed: a new form (rank-up) and/or new growth marks.
  PipChange get pipChange => PipChange.between(lookBefore, lookAfter);

  /// This moment extended up to [level] (moments merge while they wait).
  CelebrationMoment extendedTo(int level) =>
      CelebrationMoment.between(fromLevel, level);

  @override
  bool operator ==(Object other) =>
      other is CelebrationMoment &&
      other.runtimeType == runtimeType &&
      other.fromLevel == fromLevel &&
      other.toLevel == toLevel;

  @override
  int get hashCode => Object.hash(runtimeType, fromLevel, toLevel);
}

/// A level-up within a rank: a quick sparkle and a bottom sheet.
final class LevelUpMoment extends CelebrationMoment {
  const LevelUpMoment({required super.fromLevel, required super.toLevel});

  @override
  String toString() => 'LevelUpMoment($fromLevel → $toLevel)';
}

/// A new rank: a short cutscene where Pip evolves, then the rank card.
final class RankUpMoment extends CelebrationMoment {
  const RankUpMoment({required super.fromLevel, required super.toLevel});

  @override
  String toString() => 'RankUpMoment($fromLevel → $toLevel)';
}
