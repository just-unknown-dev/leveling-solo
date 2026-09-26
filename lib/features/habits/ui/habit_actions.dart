import 'dart:async';

import 'package:just_di/just_di.dart';

import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import '../data/habit.dart';
import '../state/habits_controller.dart';

/// Checks [habit] off for today with a light tap and the quest-done sound.
///
/// The feedback comes first so the tap feels instant; the controller ignores
/// a habit that is already done.
Future<void> completeHabitToday(Habit habit) async {
  JustDi.get<HapticsService>().light();
  unawaited(JustDi.get<SfxService>().play(Sfx.questDone));
  await JustDi.get<HabitsController>().completeToday(habit);
}

/// Takes back today's completion of [habit] (and its XP).
Future<void> undoHabitToday(Habit habit) async {
  JustDi.get<HapticsService>().selection();
  await JustDi.get<HabitsController>().undoCompleteToday(habit);
}
