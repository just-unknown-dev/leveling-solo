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
    this.progress,
    this.goal,
  });

  /// Deterministic: `dq:<date>:<kind>[:<uid>]`, e.g.
  /// `dq:2026-09-26:habit:<habitUid>` or `dq:2026-09-26:setup:money`.
  final String id;
  final DailyQuestKind kind;

  /// Habit or milestone uid, when the item is about one. For the meal item
  /// on a planned day: the next planned meal still to log (a meal type name
  /// such as `dinner`), or `null` once all are logged.
  final String? refUid;

  /// Habit name or milestone title; `null` for generic items (the UI names
  /// them by [kind]).
  final String? title;
  final bool done;

  /// Steps done out of [goal], for items made of several steps (the meal item
  /// on a day with a meal plan: planned meals logged). Both `null` otherwise.
  final int? progress;
  final int? goal;

  bool get isSetup => kind.isSetup;

  @override
  bool operator ==(Object other) =>
      other is DailyQuest &&
      other.id == id &&
      other.kind == kind &&
      other.refUid == refUid &&
      other.title == title &&
      other.done == done &&
      other.progress == progress &&
      other.goal == goal;

  @override
  int get hashCode =>
      Object.hash(id, kind, refUid, title, done, progress, goal);

  @override
  String toString() =>
      'DailyQuest($id${goal == null ? '' : ', $progress/$goal'}'
      '${done ? ', done' : ''})';
}

/// Today's real data, as far as the checklist needs it.
class DailyQuestInputs {
  const DailyQuestInputs({
    required this.date,
    this.habitsDue = const [],
    this.hasHabits = false,
    this.foodLogsToday = 0,
    this.plannedMeals = 0,
    this.plannedMealsLogged = 0,
    this.nextPlannedMeal,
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

  /// Meal types with something planned on [date] (0 = no meal plan today).
  final int plannedMeals;

  /// How many of those planned meal types have a logged meal on [date].
  final int plannedMealsLogged;

  /// The next planned meal type still to log, in eating order (a meal type
  /// name such as `dinner`); `null` when all are logged.
  final String? nextPlannedMeal;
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
  /// * On a day with a meal plan the meal item counts planned meals ("2 of
  ///   3") and is done once every planned meal is logged; otherwise one logged
  ///   meal of any kind is enough.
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
      final planned = inputs.plannedMeals;
      if (planned > 0) {
        final logged = inputs.plannedMealsLogged.clamp(0, planned);
        quests.add(
          DailyQuest(
            id: '$prefix:meal',
            kind: DailyQuestKind.meal,
            refUid: logged < planned ? inputs.nextPlannedMeal : null,
            done: logged >= planned,
            progress: logged,
            goal: planned,
          ),
        );
      } else {
        quests.add(
          DailyQuest(
            id: '$prefix:meal',
            kind: DailyQuestKind.meal,
            done: inputs.foodLogsToday >= 1,
          ),
        );
      }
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
