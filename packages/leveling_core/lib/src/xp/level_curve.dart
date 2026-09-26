import 'dart:math' as math;

/// Maps total XP to the player's overall level.
///
/// Advancing from level `n` costs `100 * n` XP, so reaching level `n` takes
/// `50 * n * (n - 1)` XP in total.
abstract final class LevelCurve {
  static const int _base = 100;

  static int xpToAdvanceFrom(int level) => _base * math.max(1, level);

  static int cumulativeXpForLevel(int level) {
    final n = math.max(1, level);
    return (_base ~/ 2) * n * (n - 1);
  }

  static LevelProgress resolve(int totalXp) {
    final xp = math.max(0, totalXp);
    // Closed-form estimate, then correct for floating-point rounding.
    var level = ((1 + math.sqrt(1 + 8 * xp / _base)) / 2).floor();
    level = math.max(1, level);
    while (cumulativeXpForLevel(level + 1) <= xp) {
      level++;
    }
    while (level > 1 && cumulativeXpForLevel(level) > xp) {
      level--;
    }
    final floor = cumulativeXpForLevel(level);
    return LevelProgress(
      level: level,
      totalXp: xp,
      xpIntoLevel: xp - floor,
      xpForNextLevel: cumulativeXpForLevel(level + 1) - floor,
    );
  }
}

/// Immutable snapshot of the player's level.
class LevelProgress {
  const LevelProgress({
    required this.level,
    required this.totalXp,
    required this.xpIntoLevel,
    required this.xpForNextLevel,
  });

  static const LevelProgress zero = LevelProgress(
    level: 1,
    totalXp: 0,
    xpIntoLevel: 0,
    xpForNextLevel: 100,
  );

  final int level;
  final int totalXp;
  final int xpIntoLevel;
  final int xpForNextLevel;

  /// 0.0–1.0 progress toward the next level.
  double get fraction =>
      xpForNextLevel == 0 ? 0 : (xpIntoLevel / xpForNextLevel).clamp(0.0, 1.0);

  int get xpRemaining => xpForNextLevel - xpIntoLevel;

  @override
  bool operator ==(Object other) =>
      other is LevelProgress &&
      other.level == level &&
      other.totalXp == totalXp &&
      other.xpIntoLevel == xpIntoLevel &&
      other.xpForNextLevel == xpForNextLevel;

  @override
  int get hashCode => Object.hash(level, totalXp, xpIntoLevel, xpForNextLevel);
}
