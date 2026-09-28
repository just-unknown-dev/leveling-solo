import 'package:flutter/foundation.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/leveling/xp_engine.dart';
import '../../../l10n/l10n.dart';
import '../../habits/state/habits_controller.dart';
import '../../pip/pip_lines.dart';
import 'daily_quests_controller.dart';

/// Pip's line for Today ([PipLines.today]), chosen from the day's state.
/// Its expression is also the portrait's on the character card.
PipLine todayPipLine(DailyQuestsController quests, AppLocalizations l10n) {
  final xp = JustDi.get<XpEngine>();
  final habits = JustDi.get<HabitsController>();
  final list = quests.quests.value;
  final progress = xp.progress.value;
  var streakLeft = 0;
  var missed = false;
  var habitsDue = 0;
  for (final quest in list) {
    if (quest.kind != DailyQuestKind.habit) continue;
    habitsDue++;
    final habit = quests.habitFor(quest);
    if (habit == null || quest.done) continue;
    final stats = habits.statsFor(habit);
    if (stats.currentStreak > 0) streakLeft++;
    if (stats.shouldNudge) missed = true;
  }
  final facts = PipTodayFacts(
    hour: JustDi.get<Clock>().now().hour,
    questsDone: quests.completedCount.value,
    questsTotal: quests.countedTotal.value,
    hasHabits: habits.habits.value.isNotEmpty,
    habitsDue: habitsDue,
    streakHabitsLeft: streakLeft,
    missedYesterday: missed,
    // "No meal logged yet" only while nothing is logged: on a planned day
    // with some planned meals logged, the meal item is open but on its way.
    mealOpen: list.any(
      (q) =>
          q.kind == DailyQuestKind.meal &&
          !q.done &&
          (q.progress == null || q.progress == 0),
    ),
    xpToNextLevel: progress.xpRemaining,
    xpForLevel: progress.xpForNextLevel,
    nextLevel: progress.level + 1,
    levelsToNextForm: PipLook.forLevel(progress.level).levelsToNextForm,
  );
  return PipLines.today(facts, l10n);
}

/// The signals [todayPipLine] reads.
List<ValueListenable<Object?>> todayPipSignals(DailyQuestsController quests) {
  final habits = JustDi.get<HabitsController>();
  return [
    quests.quests,
    JustDi.get<XpEngine>().progress,
    habits.habits,
    habits.stats,
  ];
}
