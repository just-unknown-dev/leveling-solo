import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/router/routes.dart';
import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/services/app_lifecycle_watcher.dart';
import '../../../l10n/l10n.dart';
import '../../custom/data/quest.dart';
import '../../custom/data/quest_milestone.dart';
import '../../custom/state/custom_controller.dart';
import '../../finances/state/finances_controller.dart';
import '../../habits/data/habit.dart';
import '../../habits/state/habits_controller.dart';
import '../../health/domain/health_framework.dart';
import '../../health/state/health_controller.dart';
import '../../health/state/meal_plan_controller.dart';

/// What tapping a daily quest did.
sealed class DailyQuestAction {
  const DailyQuestAction();
}

/// The quest was completed in place (a habit, a milestone, or the next
/// planned meal logged as planned). [undo] takes it back, XP included.
final class DailyQuestCompleted extends DailyQuestAction {
  const DailyQuestCompleted({required this.undo, this.message});

  final Future<void> Function() undo;

  /// What was done, when the quest's title alone does not say it (e.g.
  /// "Dinner logged · 540 kcal"); localized.
  final String? message;
}

/// The quest is done by logging something: open [route].
final class DailyQuestOpenRoute extends DailyQuestAction {
  const DailyQuestOpenRoute(this.route);

  final String route;
}

/// Nothing to do (already done, or the habit or milestone is gone).
final class DailyQuestNoop extends DailyQuestAction {
  const DailyQuestNoop();
}

/// Today's checklist ([DailyQuests.build]) from the live controllers.
///
/// Rebuilds whenever a source changes or the day rolls over. Nothing is ever
/// marked done without a matching record. [completedCount] also drives the
/// rewarded mini-game plays (the rewards controller listens to it).
class DailyQuestsController {
  DailyQuestsController({
    required HabitsController habits,
    required HealthController health,
    required FinancesController finances,
    required CustomController custom,
    required KvService kv,
    required Clock clock,
    ValueListenable<LocalDate>? today,
    MealPlanController? mealPlan,
  }) : _habits = habits,
       _health = health,
       _finances = finances,
       _custom = custom,
       _kv = kv,
       _clock = clock,
       _today = today,
       _mealPlan = mealPlan {
    _sources = [
      habits.habits,
      habits.stats,
      health.todayFood,
      health.todayActivities,
      finances.monthTransactions,
      finances.recentTransactions,
      finances.onboardingDone,
      custom.activeQuests,
      custom.milestonesByQuest,
      focusAreas,
      // Today's plan against today's log (the plan, the day and the food).
      ?mealPlan?.todayProgress,
    ];
    for (final source in _sources) {
      source.addListener(_rebuild);
    }
    _today?.addListener(_onDayChanged);
    // The name and focus areas can change elsewhere (Profile, sync).
    _watches = [
      for (final key in [StorageKeys.focusAreas, StorageKeys.profileName])
        kv.watch(key).listen((_) => unawaited(load())),
    ];
    _rebuild();
  }

  /// The controller registered in [JustDi]; when the app did not register
  /// one (older wiring, some tests) it is built from [JustDi] and registered.
  static DailyQuestsController get instance {
    final existing = JustDi.getOrNull<DailyQuestsController>();
    if (existing != null) return existing;
    final created = DailyQuestsController(
      habits: JustDi.get<HabitsController>(),
      health: JustDi.get<HealthController>(),
      finances: JustDi.get<FinancesController>(),
      custom: JustDi.get<CustomController>(),
      kv: JustDi.get<KvService>(),
      clock: JustDi.get<Clock>(),
      today: JustDi.getOrNull<AppLifecycleWatcher>()?.today,
      mealPlan: JustDi.getOrNull<MealPlanController>(),
    );
    JustDi.registerSingleton<DailyQuestsController>(created);
    unawaited(created.load());
    return created;
  }

  final HabitsController _habits;
  final HealthController _health;
  final FinancesController _finances;
  final CustomController _custom;
  final KvService _kv;
  final Clock _clock;
  final ValueListenable<LocalDate>? _today;
  final MealPlanController? _mealPlan;
  late final List<ValueListenable<Object?>> _sources;
  late final List<StreamSubscription<String?>> _watches;

  /// Today's checklist, in [DailyQuests.build] order.
  final Signal<List<DailyQuest>> quests = Signal<List<DailyQuest>>(const []);

  /// Done items, setup prompts excluded.
  final Signal<int> completedCount = Signal<int>(0);

  /// Items that count toward the day (setup prompts excluded).
  final Signal<int> countedTotal = Signal<int>(0);

  /// Areas the user focuses on (empty = all), from [StorageKeys.focusAreas].
  final Signal<Set<XpCategory>> focusAreas = Signal<Set<XpCategory>>(const {});

  /// What Pip calls the user ([StorageKeys.profileName]); null when unset.
  final Signal<String?> profileName = Signal<String?>(null);

  /// Date the checklist was built for.
  LocalDate get date => _clock.today();

  /// Milestone uid → its quest, for the current checklist.
  final Map<String, Quest> _milestoneQuests = {};

  bool _disposed = false;

  /// Reads the synced settings the checklist depends on (focus areas and
  /// the user's name), then rebuilds.
  Future<void> load() async {
    final focus = parseFocusAreas(await _kv.readString(StorageKeys.focusAreas));
    final name = (await _kv.readString(StorageKeys.profileName))?.trim();
    if (_disposed) return;
    if (!setEquals(focus, focusAreas.value)) focusAreas.value = focus;
    profileName.value = name == null || name.isEmpty ? null : name;
    _rebuild();
  }

  /// Saves the focus areas (empty = all areas).
  Future<void> setFocusAreas(Set<XpCategory> areas) async {
    focusAreas.value = Set.unmodifiable(areas);
    await _kv.writeString(StorageKeys.focusAreas, encodeFocusAreas(areas));
  }

  /// Saves what Pip calls the user (blank clears it).
  Future<void> setProfileName(String name) async {
    final cleaned = name.trim();
    profileName.value = cleaned.isEmpty ? null : cleaned;
    if (cleaned.isEmpty) {
      await _kv.delete(StorageKeys.profileName);
    } else {
      await _kv.writeString(StorageKeys.profileName, cleaned);
    }
  }

  /// Rebuilds the checklist now (normally automatic).
  void refresh() => _rebuild();

  // --- Details for the UI ---

  /// The habit behind a habit item.
  Habit? habitFor(DailyQuest quest) =>
      quest.kind == DailyQuestKind.habit && quest.refUid != null
      ? _habits.habitByUid(quest.refUid!)
      : null;

  /// The milestone behind a milestone item.
  QuestMilestone? milestoneFor(DailyQuest quest) {
    if (quest.kind != DailyQuestKind.milestone) return null;
    final uid = quest.refUid;
    final owner = _milestoneQuests[uid];
    if (uid == null || owner == null) return null;
    return _custom.milestonesByQuest.value[owner.uid]
        ?.where((m) => m.uid == uid)
        .firstOrNull;
  }

  /// The quest a milestone item belongs to.
  Quest? questFor(DailyQuest quest) => quest.kind == DailyQuestKind.milestone
      ? _milestoneQuests[quest.refUid]
      : null;

  /// XP the item pays under the current policy (null for setup prompts).
  int? rewardXp(DailyQuest quest, {XpPolicy policy = XpPolicy.current}) =>
      switch (quest.kind) {
        DailyQuestKind.habit =>
          policy.habitCompletionPerLevel * (habitFor(quest)?.level ?? 1),
        DailyQuestKind.meal => policy.foodLog,
        DailyQuestKind.move =>
          policy.activityPerLevel * _health.activityLevel.value,
        DailyQuestKind.spend => policy.transactionLog,
        DailyQuestKind.milestone => policy.milestone,
        DailyQuestKind.setupHabit ||
        DailyQuestKind.setupQuest ||
        DailyQuestKind.setupMoney => null,
      };

  /// Where the item's editor or page is.
  String routeFor(DailyQuest quest) => switch (quest.kind) {
    DailyQuestKind.habit =>
      quest.refUid == null ? Routes.habits : Routes.habit(quest.refUid!),
    DailyQuestKind.milestone => switch (questFor(quest)) {
      final owner? => Routes.quest(owner.uid),
      null => Routes.quests,
    },
    // On a planned day: Add food with the next planned meal on the plate.
    DailyQuestKind.meal => switch (quest.refUid) {
      final next? when quest.goal != null => Routes.foodNewFor(
        next,
        fromPlan: true,
      ),
      _ => Routes.foodNew,
    },
    DailyQuestKind.move => Routes.activityNew,
    DailyQuestKind.spend => Routes.transactionNew(kind: 'expense'),
    DailyQuestKind.setupHabit => Routes.habitNew,
    DailyQuestKind.setupQuest => Routes.questNew,
    DailyQuestKind.setupMoney => Routes.finances,
  };

  /// Whether the item is completed in place (a tick) rather than by logging:
  /// habits, milestones, and the meal item on a planned day while a planned
  /// meal is still to log (the tick logs it as planned; a done meal item is
  /// not taken back).
  static bool completesInPlace(DailyQuest quest) =>
      quest.kind == DailyQuestKind.habit ||
      quest.kind == DailyQuestKind.milestone ||
      (quest.kind == DailyQuestKind.meal && quest.goal != null && !quest.done);

  // --- Actions ---

  /// Completes [quest]: habits and milestones in place (with an undo), the
  /// meal item on a planned day by logging the next planned meal as planned
  /// (with an undo and a message), everything else by opening the editor
  /// that logs it.
  Future<DailyQuestAction> complete(DailyQuest quest) async {
    if (quest.kind == DailyQuestKind.meal && quest.goal != null) {
      return _logNextPlanned(quest);
    }
    switch (quest.kind) {
      case DailyQuestKind.habit:
        final habit = habitFor(quest);
        if (habit == null || _habits.statsFor(habit).doneToday) {
          return const DailyQuestNoop();
        }
        await _habits.completeToday(habit);
        return DailyQuestCompleted(
          undo: () => _habits.undoCompleteTodayByUid(habit.uid),
        );
      case DailyQuestKind.milestone:
        final milestone = milestoneFor(quest);
        if (milestone == null || milestone.completed) {
          return const DailyQuestNoop();
        }
        await _custom.toggleMilestone(milestone);
        return DailyQuestCompleted(undo: () => _reopenMilestone(milestone.uid));
      case DailyQuestKind.meal:
      case DailyQuestKind.move:
      case DailyQuestKind.spend:
      case DailyQuestKind.setupHabit:
      case DailyQuestKind.setupQuest:
      case DailyQuestKind.setupMoney:
        return DailyQuestOpenRoute(routeFor(quest));
    }
  }

  /// Takes back today's completion of a habit or milestone item.
  Future<void> uncomplete(DailyQuest quest) async {
    switch (quest.kind) {
      case DailyQuestKind.habit:
        final habit = habitFor(quest);
        if (habit != null) await _habits.undoCompleteToday(habit);
      case DailyQuestKind.milestone:
        final uid = quest.refUid;
        if (uid != null) await _reopenMilestone(uid);
      case _:
        break;
    }
  }

  /// Logs the next planned meal still to log today, as planned. It earns
  /// what any meal earns, through the ledger; the undo deletes it.
  Future<DailyQuestAction> _logNextPlanned(DailyQuest quest) async {
    final plan = _mealPlan;
    if (plan == null || quest.done) return const DailyQuestNoop();
    final refUid = quest.refUid;
    final next =
        plan.todayProgress.value.next ??
        (refUid == null ? null : MealType.fromName(refUid));
    if (next == null) return const DailyQuestNoop();
    final String mealId;
    try {
      mealId = await plan.logPlanned(next);
    } on StateError {
      // The plan changed meanwhile (nothing planned for that meal now).
      return const DailyQuestNoop();
    }
    final kcal = _health.todayFood.value
        .where((e) => e.mealId == mealId)
        .fold(0, (sum, e) => sum + e.calories);
    return DailyQuestCompleted(
      undo: () async {
        await _health.deleteMeal(mealId);
      },
      message: L10n.current.planQuestMealLogged(next.title, kcal),
    );
  }

  Future<void> _reopenMilestone(String uid) async {
    for (final list in _custom.milestonesByQuest.value.values) {
      for (final milestone in list) {
        if (milestone.uid == uid && milestone.completed) {
          await _custom.toggleMilestone(milestone);
          return;
        }
      }
    }
  }

  // --- Building ---

  void _onDayChanged() {
    _rebuild();
    unawaited(load());
  }

  void _rebuild() {
    if (_disposed) return;
    final built = DailyQuests.build(inputs());
    if (!listEquals(built, quests.value)) quests.value = built;
    completedCount.value = DailyQuests.completedCount(built);
    countedTotal.value = DailyQuests.countedTotal(built);
  }

  /// Today's inputs, gathered from the controllers.
  @visibleForTesting
  DailyQuestInputs inputs() {
    final today = date;

    // Habits due today; weekly habits already at their target rest (the
    // same list as the Habits header).
    final habitsDue = [
      for (final habit in _habits.activeToday)
        (
          uid: habit.uid,
          name: habit.name,
          done: _habits.statsFor(habit).doneToday,
        ),
    ];

    var longest = 0;
    for (final log in _health.todayActivities.value) {
      if (log.date == today && log.durationMinutes > longest) {
        longest = log.durationMinutes;
      }
    }

    final transactionsToday = _finances.monthTransactions.value
        .where((t) => t.date == today)
        .length;
    final moneyStarted =
        _finances.onboardingDone.value ||
        _finances.recentTransactions.value.isNotEmpty;

    final openQuests = _custom.activeQuests.value
        .where((q) => !q.isCompleted && !q.archived)
        .toList();

    final plan = _mealPlan?.todayProgress.value ?? PlanProgress.none;

    return DailyQuestInputs(
      date: today,
      habitsDue: habitsDue,
      hasHabits: _habits.habits.value.isNotEmpty,
      // One meal is one log, however many foods are on the plate.
      foodLogsToday: _health.todayMeals.value
          .where((m) => m.date == today)
          .length,
      // On a planned day the meal item counts planned meals logged.
      plannedMeals: plan.planned.length,
      plannedMealsLogged: plan.logged.length,
      nextPlannedMeal: plan.next?.name,
      longestActivityMinutesToday: longest,
      transactionsToday: transactionsToday,
      moneyStarted: moneyStarted,
      nextMilestone: _nextMilestone(openQuests, today),
      hasActiveQuests: openQuests.isNotEmpty,
      focusAreas: focusAreas.value,
    );
  }

  /// The milestone of the most recent active quest that has one to show:
  /// one completed today (so the row stays done), else the first open one.
  ({String uid, String title, bool done})? _nextMilestone(
    List<Quest> openQuests,
    LocalDate today,
  ) {
    _milestoneQuests.clear();
    // Active quests are newest first.
    for (final quest in openQuests) {
      final current = _custom.currentMilestones(quest);
      final doneToday = current.where((m) => m.completedOn == today);
      final open = current.where((m) => !m.completed);
      final pick = doneToday.firstOrNull ?? open.firstOrNull;
      if (pick == null) continue;
      _milestoneQuests[pick.uid] = quest;
      return (uid: pick.uid, title: pick.title, done: pick.completed);
    }
    return null;
  }

  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_rebuild);
    }
    _today?.removeListener(_onDayChanged);
    for (final watch in _watches) {
      unawaited(watch.cancel());
    }
  }

  /// Parses the stored comma list of area names (`LifeCategory` names, which
  /// match [XpCategory] names).
  static Set<XpCategory> parseFocusAreas(String? raw) => {
    for (final name in (raw ?? '').split(','))
      ?XpCategory.tryParse(name.trim()),
  };

  static String encodeFocusAreas(Set<XpCategory> areas) => [
    for (final category in XpCategory.values)
      if (areas.contains(category)) category.name,
  ].join(',');
}
