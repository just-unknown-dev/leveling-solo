import '../time/local_date.dart';

/// Unit in which a habit's streak and level progress are counted.
enum PeriodUnit { day, week }

/// How often a habit is meant to be done.
sealed class HabitSchedule {
  const HabitSchedule();

  static const HabitSchedule daily = DailySchedule();

  /// Streak / progress unit: scheduled days or ISO weeks.
  PeriodUnit get unit;

  /// Whether the habit is expected on [date]. Weekly-count habits can be done
  /// on any day, so they report `true` for every date.
  bool isScheduledOn(LocalDate date);

  /// Compact storage form: `daily`, `weekly:3`, `days:1,3,5`.
  String encode();

  /// Parses [encode] output, falling back to [daily] for unknown values.
  static HabitSchedule decode(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.startsWith('weekly:')) {
      final times = int.tryParse(value.substring('weekly:'.length));
      if (times != null && times >= 1 && times <= 7) {
        return TimesPerWeekSchedule(times);
      }
    } else if (value.startsWith('days:')) {
      final days = value
          .substring('days:'.length)
          .split(',')
          .map((d) => int.tryParse(d.trim()))
          .whereType<int>()
          .where((d) => d >= DateTime.monday && d <= DateTime.sunday)
          .toSet();
      if (days.isNotEmpty) return WeekdaysSchedule(days);
    }
    return daily;
  }
}

/// Every day.
final class DailySchedule extends HabitSchedule {
  const DailySchedule();

  @override
  PeriodUnit get unit => PeriodUnit.day;

  @override
  bool isScheduledOn(LocalDate date) => true;

  @override
  String encode() => 'daily';

  @override
  bool operator ==(Object other) => other is DailySchedule;

  @override
  int get hashCode => 0;
}

/// A number of times per ISO week (Monday–Sunday), on any days.
final class TimesPerWeekSchedule extends HabitSchedule {
  const TimesPerWeekSchedule(this.times)
    : assert(times >= 1 && times <= 7, 'times must be 1..7');

  final int times;

  @override
  PeriodUnit get unit => PeriodUnit.week;

  @override
  bool isScheduledOn(LocalDate date) => true;

  @override
  String encode() => 'weekly:$times';

  @override
  bool operator ==(Object other) =>
      other is TimesPerWeekSchedule && other.times == times;

  @override
  int get hashCode => times;
}

/// Specific weekdays (ISO numbering: 1 = Monday ... 7 = Sunday).
final class WeekdaysSchedule extends HabitSchedule {
  WeekdaysSchedule(Set<int> days)
    : days = Set.unmodifiable(days.toList()..sort()),
      assert(days.isNotEmpty, 'at least one weekday is required');

  final Set<int> days;

  @override
  PeriodUnit get unit => PeriodUnit.day;

  @override
  bool isScheduledOn(LocalDate date) => days.contains(date.weekday);

  @override
  String encode() => 'days:${days.join(',')}';

  @override
  bool operator ==(Object other) =>
      other is WeekdaysSchedule &&
      other.days.length == days.length &&
      other.days.containsAll(days);

  @override
  int get hashCode => Object.hashAllUnordered(days);
}
