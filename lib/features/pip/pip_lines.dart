import 'package:flutter/foundation.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../l10n/l10n.dart';

/// One thing Pip says on a screen, with the face Pip makes saying it.
@immutable
class PipLine {
  const PipLine(this.text, {this.expression = PipExpression.neutral});

  final String text;
  final PipExpression expression;

  @override
  bool operator ==(Object other) =>
      other is PipLine && other.text == text && other.expression == expression;

  @override
  int get hashCode => Object.hash(text, expression);

  @override
  String toString() => 'PipLine(${expression.name}: $text)';
}

/// What Pip may comment on, on Today. Plain data, so the choice of line is
/// easy to test.
@immutable
class PipTodayFacts {
  const PipTodayFacts({
    required this.hour,
    required this.questsDone,
    required this.questsTotal,
    this.hasHabits = false,
    this.habitsDue = 0,
    this.streakHabitsLeft = 0,
    this.missedYesterday = false,
    this.mealOpen = false,
    this.xpToNextLevel = 0,
    this.xpForLevel = 0,
    this.nextLevel = 2,
    this.levelsToNextForm,
  });

  /// Local hour of day (0–23).
  final int hour;

  /// Daily quests done and counted (setup prompts excluded).
  final int questsDone;
  final int questsTotal;

  /// Whether the user has any habit, and how many are due today.
  final bool hasHabits;
  final int habitsDue;

  /// Habits due today, not done yet, whose streak is running.
  final int streakHabitsLeft;

  /// A habit was missed once in a row ("never miss twice").
  final bool missedYesterday;

  /// The meal quest is on the list and not done.
  final bool mealOpen;

  /// XP still needed for [nextLevel], out of [xpForLevel].
  final int xpToNextLevel;
  final int xpForLevel;
  final int nextLevel;

  /// Levels until Pip's next form; null at the final form.
  final int? levelsToNextForm;
}

/// Chooses the one line Pip says on a screen. Pip encourages and suggests;
/// it never scolds.
abstract final class PipLines {
  /// From this hour, open habits with a streak get a gentle nudge.
  static const int eveningHour = 17;

  /// From this hour (until 5 am), Pip suggests leaving the rest for tomorrow.
  static const int lateHour = 22;

  /// From this hour, an unlogged meal gets a suggestion.
  static const int afternoonHour = 14;

  /// "Close to a level" means at most this share of the level is left.
  static const double closeToLevelShare = 0.2;

  /// Evolution is "soon" within this many levels.
  static const int evolutionSoonLevels = 2;

  /// Today's line, in this order: all done, streak at risk (evening), late
  /// night, missed yesterday, meal not logged (afternoon), close to a level,
  /// evolution soon, rest day, new user, quests left.
  static PipLine today(PipTodayFacts facts, AppLocalizations l10n) {
    final left = facts.questsTotal - facts.questsDone;
    final late = facts.hour >= lateHour || facts.hour < 5;

    if (facts.questsTotal > 0 && left <= 0) {
      return PipLine(l10n.pipLineAllDone, expression: PipExpression.happy);
    }
    if (facts.streakHabitsLeft > 0 && facts.hour >= eveningHour) {
      return PipLine(
        l10n.pipLineStreakAtRisk(facts.streakHabitsLeft),
        expression: PipExpression.happy,
      );
    }
    if (late && left > 0) {
      return PipLine(l10n.pipLineLateNight, expression: PipExpression.sleepy);
    }
    if (facts.missedYesterday) {
      return PipLine(
        l10n.pipLineMissedYesterday,
        expression: PipExpression.sleepy,
      );
    }
    if (facts.mealOpen && facts.hour >= afternoonHour) {
      return PipLine(
        l10n.pipLineMealNotLogged,
        expression: PipExpression.thinking,
      );
    }
    if (facts.xpToNextLevel > 0 &&
        facts.xpForLevel > 0 &&
        facts.xpToNextLevel <= facts.xpForLevel * closeToLevelShare) {
      return PipLine(
        l10n.pipLineCloseToLevel(facts.xpToNextLevel, facts.nextLevel),
        expression: PipExpression.happy,
      );
    }
    final toForm = facts.levelsToNextForm;
    if (toForm != null && toForm > 0 && toForm <= evolutionSoonLevels) {
      return PipLine(
        l10n.pipLineEvolutionSoon(toForm),
        expression: PipExpression.happy,
      );
    }
    if (facts.hasHabits && facts.habitsDue == 0) {
      return PipLine(l10n.pipLineRestDay, expression: PipExpression.sleepy);
    }
    if (!facts.hasHabits && facts.questsDone == 0) {
      return PipLine(l10n.pipLineNewUser, expression: PipExpression.thinking);
    }
    if (left > 0) {
      return PipLine(l10n.pipLineQuestsLeft(left));
    }
    return PipLine(l10n.pipLineNewUser, expression: PipExpression.thinking);
  }
}
