/// Level gates for custom quests.
///
/// Each quest level has its own milestone set. A quest advances only when every
/// milestone at its current level is done; at [maxLevel] finishing the last
/// set completes the quest.
abstract final class QuestRules {
  static const int maxLevel = 5;

  static bool _allDone(Iterable<bool> milestonesDone) =>
      milestonesDone.isNotEmpty && milestonesDone.every((done) => done);

  /// [milestonesDone] holds the completion state of each milestone at [level].
  static bool canLevelUp({
    required int level,
    required Iterable<bool> milestonesDone,
  }) => level < maxLevel && _allDone(milestonesDone);

  static bool canComplete({
    required int level,
    required Iterable<bool> milestonesDone,
  }) => level >= maxLevel && _allDone(milestonesDone);
}
