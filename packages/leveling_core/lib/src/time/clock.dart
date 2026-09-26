import 'local_date.dart';

/// Source of the current time, injectable so rules can be tested at any date.
abstract interface class Clock {
  DateTime now();
}

/// The device clock.
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// A clock frozen at [value]; tests move it by assigning a new value.
class FixedClock implements Clock {
  FixedClock(this.value);

  DateTime value;

  @override
  DateTime now() => value;
}

extension ClockDates on Clock {
  /// Today's calendar date in the clock's timezone.
  LocalDate today() => LocalDate.fromDateTime(now());

  /// Current instant as a UTC ISO-8601 string with exactly millisecond
  /// precision (`2026-09-25T09:00:00.000Z`), used for `updated_at` stamps.
  /// Fixed precision keeps stamps comparable as plain strings.
  String nowUtcIso() => utcIsoMillis(now());
}

/// [time] as a millisecond-precision UTC ISO-8601 string.
String utcIsoMillis(DateTime time) => DateTime.fromMillisecondsSinceEpoch(
  time.millisecondsSinceEpoch,
  isUtc: true,
).toIso8601String();

/// Orders two `updated_at` stamps (last-writer-wins). Parses them, so stamps
/// written with different precision still compare correctly.
int compareStamps(String a, String b) =>
    DateTime.parse(a).compareTo(DateTime.parse(b));
