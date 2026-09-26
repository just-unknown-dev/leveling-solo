import '../time/local_date.dart';

/// Rules for the 4-level physical-activity path.
abstract final class ActivityRules {
  static const int maxLevel = 4;

  /// Minimum session length that counts toward progress and earns XP.
  static const int minQualifyingMinutes = 10;

  static bool isQualifying(int durationMinutes) =>
      durationMinutes >= minQualifyingMinutes;

  /// Qualifying active days needed to advance from [level] (0 at max).
  static int daysRequired(int level) {
    if (level >= maxLevel) return 0;
    return switch (level) {
      1 => 7,
      2 => 14,
      _ => 20,
    };
  }

  /// Distinct days on or after [levelStartedOn] (and not after [today]) with
  /// at least one qualifying session.
  static int qualifyingDaysSince(
    Iterable<({LocalDate date, int minutes})> sessions, {
    required LocalDate levelStartedOn,
    required LocalDate today,
  }) => sessions
      .where(
        (s) =>
            isQualifying(s.minutes) &&
            !s.date.isBefore(levelStartedOn) &&
            !s.date.isAfter(today),
      )
      .map((s) => s.date)
      .toSet()
      .length;

  static bool canLevelUp({required int level, required int qualifyingDays}) =>
      level < maxLevel && qualifyingDays >= daysRequired(level);
}
