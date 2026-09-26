import 'local_date.dart';

/// An ISO-8601 week (e.g. `2026-W39`).
///
/// Weeks run Monday to Sunday and belong to the year that holds their
/// Thursday, so week 1 is the week containing the year's first Thursday. The
/// first and last days of a calendar year can therefore sit in a week of the
/// neighbouring year (2027-01-01 is in 2026-W53), and some years have 53 weeks.
class IsoWeek implements Comparable<IsoWeek> {
  /// Week [week] of ISO year [year]. Out-of-range weeks roll over, like
  /// [YearMonth] months do: `IsoWeek(2025, 53)` is 2026-W01.
  factory IsoWeek(int year, int week) =>
      of(_week1Monday(year).addDays((week - 1) * 7));

  const IsoWeek._(this.year, this.week);

  /// The ISO week containing [date].
  static IsoWeek of(LocalDate date) {
    final thursday = date.addDays(DateTime.thursday - date.weekday);
    final year = thursday.year;
    final week = LocalDate(year, 1, 1).daysUntil(thursday) ~/ 7 + 1;
    return IsoWeek._(year, week);
  }

  /// Number of ISO weeks in [year] (52 or 53).
  static int weeksInYear(int year) => of(LocalDate(year, 12, 28)).week;

  /// Parses a `yyyy-Www` key; `null` when [key] is not a valid week.
  static IsoWeek? tryParse(String? key) {
    if (key == null) return null;
    final match = _keyPattern.firstMatch(key.trim());
    if (match == null) return null;
    final year = int.parse(match.group(1)!);
    final week = int.parse(match.group(2)!);
    if (week < 1 || week > weeksInYear(year)) return null;
    return IsoWeek._(year, week);
  }

  static final RegExp _keyPattern = RegExp(r'^(\d{4})-W(\d{2})$');

  /// January 4th is always in week 1.
  static LocalDate _week1Monday(int year) => LocalDate(year, 1, 4).weekStart;

  /// ISO week-numbering year (can differ from the calendar year of a date).
  final int year;

  /// 1..53.
  final int week;

  /// Stable `yyyy-Www` key used for storage and deterministic ids.
  String get key =>
      '${year.toString().padLeft(4, '0')}-W${week.toString().padLeft(2, '0')}';

  LocalDate get monday => _week1Monday(year).addDays((week - 1) * 7);
  LocalDate get sunday => monday.addDays(6);

  bool contains(LocalDate date) =>
      !date.isBefore(monday) && !date.isAfter(sunday);

  IsoWeek get next => of(monday.addDays(7));
  IsoWeek get previous => of(monday.addDays(-7));

  @override
  int compareTo(IsoWeek other) =>
      year != other.year ? year - other.year : week - other.week;

  @override
  bool operator ==(Object other) =>
      other is IsoWeek && other.year == year && other.week == week;

  @override
  int get hashCode => Object.hash(year, week);

  @override
  String toString() => key;
}
