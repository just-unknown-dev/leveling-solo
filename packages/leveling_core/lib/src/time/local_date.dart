/// A calendar date with no time of day and no timezone.
///
/// All arithmetic runs on UTC midnights, so adding days or measuring the gap
/// between two dates is exact even across daylight-saving transitions (where a
/// local "day" can be 23 or 25 hours long).
class LocalDate implements Comparable<LocalDate> {
  LocalDate(int year, int month, int day)
    : _utc = DateTime.utc(year, month, day);

  const LocalDate._(this._utc);

  /// The calendar date of [dateTime] in its own timezone (local or UTC).
  factory LocalDate.fromDateTime(DateTime dateTime) =>
      LocalDate(dateTime.year, dateTime.month, dateTime.day);

  /// Parses a `yyyy-MM-dd` key; `null` when [key] is not a valid date.
  static LocalDate? tryParse(String? key) {
    if (key == null) return null;
    final match = _keyPattern.firstMatch(key.trim());
    if (match == null) return null;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = LocalDate(year, month, day);
    // Reject overflowing inputs such as 2026-02-31.
    if (date.month != month || date.day != day) return null;
    return date;
  }

  /// Parses a `yyyy-MM-dd` key, throwing [FormatException] when invalid.
  static LocalDate parse(String key) =>
      tryParse(key) ?? (throw FormatException('Invalid date key', key));

  static final RegExp _keyPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// ISO weekday: 1 = Monday ... 7 = Sunday.
  int get weekday => _utc.weekday;

  LocalDate addDays(int days) =>
      LocalDate._(DateTime.utc(year, month, day + days));

  /// Whole days from this date to [other] (negative when [other] is earlier).
  int daysUntil(LocalDate other) => other._utc.difference(_utc).inDays;

  /// Monday of the ISO week containing this date.
  LocalDate get weekStart => addDays(-(weekday - 1));

  YearMonth get yearMonth => YearMonth(year, month);

  /// Local midnight at the start of this date, for display formatting.
  DateTime toDateTime() => DateTime(year, month, day);

  bool isBefore(LocalDate other) => _utc.isBefore(other._utc);
  bool isAfter(LocalDate other) => _utc.isAfter(other._utc);

  /// Stable `yyyy-MM-dd` key used for storage and deterministic ids.
  String get key =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(LocalDate other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is LocalDate && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => key;
}

/// A calendar month (e.g. 2026-09).
class YearMonth implements Comparable<YearMonth> {
  YearMonth(int year, int month)
    : year = DateTime.utc(year, month).year,
      month = DateTime.utc(year, month).month;

  final int year;
  final int month;

  LocalDate get firstDay => LocalDate(year, month, 1);
  LocalDate get lastDay => LocalDate(year, month + 1, 0);

  YearMonth get previous => YearMonth(year, month - 1);
  YearMonth get next => YearMonth(year, month + 1);

  bool contains(LocalDate date) => date.year == year && date.month == month;

  /// Stable `yyyy-MM` key.
  String get key =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';

  @override
  int compareTo(YearMonth other) =>
      year != other.year ? year - other.year : month - other.month;

  @override
  bool operator ==(Object other) =>
      other is YearMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => key;
}
