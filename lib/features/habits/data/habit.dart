import 'package:just_database/just_database.dart';

import '../domain/habit_framework.dart';

String _today() => _dateKey(DateTime.now());

String _dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// A single habit the user is building, with its current level and streak.
class Habit extends DbRecord {
  Habit({
    super.id,
    required this.name,
    required this.category,
    this.level = 1,
    this.anchor = '',
    this.targetMinutes = 2,
    this.ifThenFallback = '',
    this.reminderHour = -1,
    this.reminderMinute = -1,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.levelProgressDays = 0,
    this.lastCompletedDate = '',
    String? createdAt,
    String? updatedAt,
    this.archived = false,
    this.synced = false,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String(),
       updatedAt = updatedAt ?? DateTime.now().toIso8601String();

  final String name;
  final HabitCategory category;
  final int level;
  final String anchor;
  final int targetMinutes;
  final String ifThenFallback;
  final int reminderHour;
  final int reminderMinute;
  final int currentStreak;
  final int longestStreak;

  /// Count of qualifying days accumulated at the current level (drives level-up).
  final int levelProgressDays;
  final String lastCompletedDate;
  final String createdAt;
  final String updatedAt;
  final bool archived;
  final bool synced;

  bool get hasReminder => reminderHour >= 0 && reminderMinute >= 0;

  bool get isCompletedToday => lastCompletedDate == _today();

  HabitLevelInfo get levelInfo => HabitFramework.forLevel(level);

  bool get canLevelUp =>
      level < HabitFramework.maxLevel &&
      levelProgressDays >= _daysRequiredForLevel(level);

  static int _daysRequiredForLevel(int level) => switch (level) {
    1 => 7, // 7-10 days of the micro habit
    2 => 14, // stack feels automatic
    3 => 20, // 4-5 days/week for a month
    _ => 30,
  };

  int get daysRequiredForCurrentLevel => _daysRequiredForLevel(level);

  @override
  Map<String, dynamic> toMap() => {
    'name': name,
    'category': category.name,
    'level': level,
    'anchor': anchor,
    'target_minutes': targetMinutes,
    'if_then': ifThenFallback,
    'reminder_hour': reminderHour,
    'reminder_minute': reminderMinute,
    'current_streak': currentStreak,
    'longest_streak': longestStreak,
    'level_progress_days': levelProgressDays,
    'last_completed_date': lastCompletedDate,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'archived': archived,
    'synced': synced,
  };

  Habit copyWith({
    int? id,
    String? name,
    HabitCategory? category,
    int? level,
    String? anchor,
    int? targetMinutes,
    String? ifThenFallback,
    int? reminderHour,
    int? reminderMinute,
    int? currentStreak,
    int? longestStreak,
    int? levelProgressDays,
    String? lastCompletedDate,
    String? createdAt,
    String? updatedAt,
    bool? archived,
    bool? synced,
  }) => Habit(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    level: level ?? this.level,
    anchor: anchor ?? this.anchor,
    targetMinutes: targetMinutes ?? this.targetMinutes,
    ifThenFallback: ifThenFallback ?? this.ifThenFallback,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    currentStreak: currentStreak ?? this.currentStreak,
    longestStreak: longestStreak ?? this.longestStreak,
    levelProgressDays: levelProgressDays ?? this.levelProgressDays,
    lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    archived: archived ?? this.archived,
    synced: synced ?? this.synced,
  );

  static Habit fromRow(Map<String, dynamic> row) => Habit(
    id: row['id'] as int?,
    name: row['name'] as String? ?? '',
    category: HabitCategory.fromName(row['category'] as String? ?? 'fitness'),
    level: (row['level'] as int?) ?? 1,
    anchor: row['anchor'] as String? ?? '',
    targetMinutes: (row['target_minutes'] as int?) ?? 2,
    ifThenFallback: row['if_then'] as String? ?? '',
    reminderHour: (row['reminder_hour'] as int?) ?? -1,
    reminderMinute: (row['reminder_minute'] as int?) ?? -1,
    currentStreak: (row['current_streak'] as int?) ?? 0,
    longestStreak: (row['longest_streak'] as int?) ?? 0,
    levelProgressDays: (row['level_progress_days'] as int?) ?? 0,
    lastCompletedDate: row['last_completed_date'] as String? ?? '',
    createdAt: row['created_at'] as String?,
    updatedAt: row['updated_at'] as String?,
    archived: _asBool(row['archived']),
    synced: _asBool(row['synced']),
  );

  static bool _asBool(dynamic v) =>
      v == true || v == 1 || v == '1' || v == 'true';
}

/// A daily completion record for a habit (used for streak history/calendar).
class HabitLog extends DbRecord {
  HabitLog({
    super.id,
    required this.habitId,
    required this.date,
    this.completed = true,
    this.levelAtCompletion = 1,
    String? createdAt,
    this.synced = false,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  final int habitId;
  final String date; // yyyy-MM-dd
  final bool completed;
  final int levelAtCompletion;
  final String createdAt;
  final bool synced;

  @override
  Map<String, dynamic> toMap() => {
    'habit_id': habitId,
    'date': date,
    'completed': completed,
    'level_at_completion': levelAtCompletion,
    'created_at': createdAt,
    'synced': synced,
  };

  static HabitLog fromRow(Map<String, dynamic> row) => HabitLog(
    id: row['id'] as int?,
    habitId: (row['habit_id'] as int?) ?? 0,
    date: row['date'] as String? ?? '',
    completed: Habit._asBool(row['completed']),
    levelAtCompletion: (row['level_at_completion'] as int?) ?? 1,
    createdAt: row['created_at'] as String?,
    synced: Habit._asBool(row['synced']),
  );
}

String todayKey() => _today();
String dateKey(DateTime d) => _dateKey(d);
