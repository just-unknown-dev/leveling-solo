/// Formats a [DateTime] as a stable `yyyy-MM-dd` key for day-bucketed data.
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Today's `yyyy-MM-dd` key in local time.
String todayKey() => dateKey(DateTime.now());
