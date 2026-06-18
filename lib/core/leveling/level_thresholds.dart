import 'dart:math' as math;

/// Maps cumulative XP to a profile level and progress within that level.
///
/// Each level requires progressively more XP. Level `n` (1-based) requires
/// `100 * n` XP to advance to `n + 1`, so the cumulative XP needed to *reach*
/// level `n` is the sum of `100 * k` for `k` in `1..n-1`.
abstract final class LevelThresholds {
  static const int _base = 100;

  /// XP required to advance from [level] to [level] + 1.
  static int xpToAdvanceFrom(int level) => _base * math.max(1, level);

  /// Total cumulative XP needed to *reach* [level] (level 1 == 0 XP).
  static int cumulativeXpForLevel(int level) {
    var total = 0;
    for (var k = 1; k < level; k++) {
      total += xpToAdvanceFrom(k);
    }
    return total;
  }

  /// Resolves a [LevelProgress] snapshot from a total XP amount.
  static LevelProgress resolve(int totalXp) {
    final safeXp = math.max(0, totalXp);
    var level = 1;
    while (safeXp >= cumulativeXpForLevel(level + 1)) {
      level++;
    }
    final floor = cumulativeXpForLevel(level);
    final ceil = cumulativeXpForLevel(level + 1);
    final intoLevel = safeXp - floor;
    final span = ceil - floor;
    return LevelProgress(
      level: level,
      totalXp: safeXp,
      xpIntoLevel: intoLevel,
      xpForNextLevel: span,
    );
  }
}

/// Immutable snapshot of a profile's level state.
class LevelProgress {
  const LevelProgress({
    required this.level,
    required this.totalXp,
    required this.xpIntoLevel,
    required this.xpForNextLevel,
  });

  final int level;
  final int totalXp;
  final int xpIntoLevel;
  final int xpForNextLevel;

  /// 0.0 - 1.0 progress toward the next level.
  double get fraction =>
      xpForNextLevel == 0 ? 0 : (xpIntoLevel / xpForNextLevel).clamp(0.0, 1.0);

  int get xpRemaining => xpForNextLevel - xpIntoLevel;

  static const LevelProgress zero = LevelProgress(
    level: 1,
    totalXp: 0,
    xpIntoLevel: 0,
    xpForNextLevel: _base,
  );

  static const int _base = 100;
}
