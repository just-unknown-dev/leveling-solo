import '../health/activity_rules.dart';
import '../time/local_date.dart';
import '../xp/xp_policy.dart';

/// What a Today checklist item asks for.
enum DailyQuestKind {
  habit(XpCategory.habits),
  meal(XpCategory.health),
  move(XpCategory.health),
  spend(XpCategory.finances),
  milestone(XpCategory.custom),
  setupHabit(XpCategory.habits),
  setupQuest(XpCategory.custom),
  setupMoney(XpCategory.finances);

  const DailyQuestKind(this.area);

  /// Life area the item belongs to (used for focus filtering).
  final XpCategory area;

  /// A one-time prompt to start using an area; never done, never counted.
  bool get isSetup =>
      this == setupHabit || this == setupQuest || this == setupMoney;
}

/// One item on the Today checklist.
class DailyQuest {
  const DailyQuest({
    required this.id,
    required this.kind,
    this.refUid,
    this.title,
    this.done = false,
  });

  /// Deterministic: `dq:<date>:<kind>[:<uid>]`, e.g.
  /// `dq:2026-09-26:habit:<habitUid>` or `dq:2026-09-26:setup:money`.
  final String id;
  final DailyQuestKind kind;

  /// Habit or milestone uid, when the item is about one.
  final String? refUid;

  /// Habit name or milestone title; `null` for generic items (the UI names
  /// them by [kind]).
  final String? title;
  final bool done;

  bool get isSetup => kind.isSetup;

  @override
  bool operator ==(Object other) =>
      other is DailyQuest &&
      other.id == id &&
      other.kind == kind &&
      other.refUid == refUid &&
      other.title == title &&
      other.done == done;

  @override
  int get hashCode => Object.hash(id, kind, refUid, title, done);

  @override
  String toString() => 'DailyQuest($id${done ? ', done' : ''})';
}

/// Today's real data, as far as the checklist needs it.
class DailyQuestInputs {
  const DailyQuestInputs({
    required this.date,
    this.habitsDue = const [],
    this.hasHabits = false,
    this.foodLogsToday = 0,
    this.longestActivityMinutesToday = 0,
    this.transactionsToday = 0,
    this.moneyStarted = false,
    this.nextMilestone,
    this.hasActiveQuests = false,
    this.focusAreas = const {},
  });

  final LocalDate date;

  /// Habits scheduled on [date], in display order; `done` = completed on
  /// [date].
  final List<({String uid, String name, bool done})> habitsDue;

  /// Whether the user has any habit at all (due today or not).
  final bool hasHabits;
  final int foodLogsToday;
  final int longestActivityMinutesToday;
  final int transactionsToday;

  /// Whether finance tracking has been set up.
  final bool moneyStarted;

  /// The next open milestone of an active quest, or the one completed on
  /// [date] (`done` = completed on [date]).
  final ({String uid, String title, bool done})? nextMilestone;
  final bool hasActiveQuests;

  /// Areas the user chose to focus on; empty means all of them.
  final Set<XpCategory> focusAreas;
}

/// Builds the Today checklist from real data. Nothing is ever done without a
/// matching record, so the list can be regenerated at any time.
abstract final class DailyQuests {
  /// Items in this order: habits due, meal, move, spend, milestone, then setup
  /// prompts.
  ///
  /// * Habits due are always listed.
  /// * Meal and move are health items; spend appears once money tracking has
  ///   started; the milestone is the next open one of an active quest.
  /// * A setup prompt replaces an area the user has not started (no habits,
  ///   no active quests, money not started).
  /// * With a non-empty [DailyQuestInputs.focusAreas], every item except
  ///   habits due is limited to the focus areas.
  static List<DailyQuest> build(DailyQuestInputs inputs) {
    final prefix = 'dq:${inputs.date.key}';
    final focus = inputs.focusAreas;
    bool inFocus(DailyQuestKind kind) =>
        focus.isEmpty || focus.contains(kind.area);

    final quests = <DailyQuest>[];
    final seenHabits = <String>{};
    for (final habit in inputs.habitsDue) {
      if (!seenHabits.add(habit.uid)) continue;
      quests.add(
        DailyQuest(
          id: '$prefix:habit:${habit.uid}',
          kind: DailyQuestKind.habit,
          refUid: habit.uid,
          title: habit.name,
          done: habit.done,
        ),
      );
    }

    if (inFocus(DailyQuestKind.meal)) {
      quests.add(
        DailyQuest(
          id: '$prefix:meal',
          kind: DailyQuestKind.meal,
          done: inputs.foodLogsToday >= 1,
        ),
      );
    }
    if (inFocus(DailyQuestKind.move)) {
      quests.add(
        DailyQuest(
          id: '$prefix:move',
          kind: DailyQuestKind.move,
          done: ActivityRules.isQualifying(inputs.longestActivityMinutesToday),
        ),
      );
    }
    if (inputs.moneyStarted && inFocus(DailyQuestKind.spend)) {
      quests.add(
        DailyQuest(
          id: '$prefix:spend',
          kind: DailyQuestKind.spend,
          done: inputs.transactionsToday >= 1,
        ),
      );
    }
    final milestone = inputs.nextMilestone;
    if (milestone != null && inFocus(DailyQuestKind.milestone)) {
      quests.add(
        DailyQuest(
          id: '$prefix:milestone:${milestone.uid}',
          kind: DailyQuestKind.milestone,
          refUid: milestone.uid,
          title: milestone.title,
          done: milestone.done,
        ),
      );
    }

    final hasHabits = inputs.hasHabits || inputs.habitsDue.isNotEmpty;
    final hasQuests = inputs.hasActiveQuests || milestone != null;
    if (!hasHabits && inFocus(DailyQuestKind.setupHabit)) {
      quests.add(
        DailyQuest(id: '$prefix:setup:habit', kind: DailyQuestKind.setupHabit),
      );
    }
    if (!hasQuests && inFocus(DailyQuestKind.setupQuest)) {
      quests.add(
        DailyQuest(id: '$prefix:setup:quest', kind: DailyQuestKind.setupQuest),
      );
    }
    if (!inputs.moneyStarted && inFocus(DailyQuestKind.setupMoney)) {
      quests.add(
        DailyQuest(id: '$prefix:setup:money', kind: DailyQuestKind.setupMoney),
      );
    }
    return List.unmodifiable(quests);
  }

  /// Done items, excluding setup prompts.
  static int completedCount(List<DailyQuest> quests) =>
      quests.where((q) => q.done && !q.isSetup).length;

  /// Items that count toward the day's progress (everything but setup
  /// prompts).
  static int countedTotal(List<DailyQuest> quests) =>
      quests.where((q) => !q.isSetup).length;
}
