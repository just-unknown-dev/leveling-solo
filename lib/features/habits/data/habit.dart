import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/sync_record.dart';
import '../domain/habit_framework.dart';

/// A habit the user is building. Streaks and level progress are not stored:
/// they are derived from [HabitCompletion]s with [HabitRules.computeStats].
class Habit extends SyncRecord {
  const Habit({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.name,
    required this.category,
    required this.schedule,
    required this.createdOn,
    required this.levelStartedOn,
    this.level = 1,
    this.anchor = '',
    this.targetMinutes = 2,
    this.ifThenFallback = '',
    this.reminderMinutes,
    this.archived = false,
  });

  final String name;
  final HabitCategory category;
  final HabitSchedule schedule;
  final int level;

  /// Local calendar day the habit was created (start of its history).
  final LocalDate createdOn;

  /// Local calendar day the current level started (progress counts from it).
  final LocalDate levelStartedOn;

  final String anchor;
  final int targetMinutes;
  final String ifThenFallback;

  /// Reminder time as minutes after midnight; `null` for no reminder.
  final int? reminderMinutes;
  final bool archived;

  bool get hasReminder => reminderMinutes != null;
  int get reminderHour => (reminderMinutes ?? 0) ~/ 60;
  int get reminderMinute => (reminderMinutes ?? 0) % 60;

  HabitLevelInfo get levelInfo => HabitFramework.forLevel(level);

  @override
  Map<String, dynamic> get fields => {
    'name': name,
    'category': category.name,
    'schedule': schedule.encode(),
    'level': level,
    'created_on': createdOn.key,
    'level_started_on': levelStartedOn.key,
    'anchor': anchor,
    'target_minutes': targetMinutes,
    'if_then': ifThenFallback,
    'reminder_minutes': reminderMinutes,
    'archived': archived,
  };

  Habit copyWith({
    String? name,
    HabitCategory? category,
    HabitSchedule? schedule,
    int? level,
    LocalDate? levelStartedOn,
    String? anchor,
    int? targetMinutes,
    String? ifThenFallback,
    int? reminderMinutes,
    bool clearReminder = false,
    bool? archived,
  }) => Habit(
    id: id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
    synced: synced,
    name: name ?? this.name,
    category: category ?? this.category,
    schedule: schedule ?? this.schedule,
    level: level ?? this.level,
    createdOn: createdOn,
    levelStartedOn: levelStartedOn ?? this.levelStartedOn,
    anchor: anchor ?? this.anchor,
    targetMinutes: targetMinutes ?? this.targetMinutes,
    ifThenFallback: ifThenFallback ?? this.ifThenFallback,
    reminderMinutes: clearReminder
        ? null
        : (reminderMinutes ?? this.reminderMinutes),
    archived: archived ?? this.archived,
  );

  @override
  Habit withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => Habit(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    name: name,
    category: category,
    schedule: schedule,
    level: level,
    createdOn: createdOn,
    levelStartedOn: levelStartedOn,
    anchor: anchor,
    targetMinutes: targetMinutes,
    ifThenFallback: ifThenFallback,
    reminderMinutes: reminderMinutes,
    archived: archived,
  );

  static Habit fromRow(Map<String, dynamic> row) {
    final createdOn =
        LocalDate.tryParse(row['created_on'] as String?) ??
        LocalDate(1970, 1, 1);
    return Habit(
      id: row['id'] as int?,
      uid: row['uid'] as String,
      ownerUid: row['owner_uid'] as String? ?? '',
      createdAt: row['created_at'] as String,
      updatedAt: row['updated_at'] as String,
      deletedAt: row['deleted_at'] as String?,
      synced: dbBool(row['synced']),
      name: row['name'] as String? ?? '',
      category: HabitCategory.fromName(row['category'] as String? ?? ''),
      schedule: HabitSchedule.decode(row['schedule'] as String?),
      level: (row['level'] as int?) ?? 1,
      createdOn: createdOn,
      levelStartedOn:
          LocalDate.tryParse(row['level_started_on'] as String?) ?? createdOn,
      anchor: row['anchor'] as String? ?? '',
      targetMinutes: (row['target_minutes'] as int?) ?? 2,
      ifThenFallback: row['if_then'] as String? ?? '',
      reminderMinutes: row['reminder_minutes'] as int?,
      archived: dbBool(row['archived']),
    );
  }
}

/// One day on which a habit was done. The uid is `habitUid_date`, so the
/// same completion made on two devices is a single record.
class HabitCompletion extends SyncRecord {
  const HabitCompletion({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.habitUid,
    required this.date,
    required this.levelAtCompletion,
  });

  final String habitUid;
  final LocalDate date;
  final int levelAtCompletion;

  /// Local day the completion was entered (used to limit backfilling XP).
  LocalDate get recordedOn =>
      LocalDate.fromDateTime(DateTime.parse(createdAt).toLocal());

  HabitCompletionSource toXpSource() => HabitCompletionSource(
    habitUid: habitUid,
    habitLevel: levelAtCompletion,
    date: date,
    recordedOn: recordedOn,
  );

  @override
  Map<String, dynamic> get fields => {
    'habit_uid': habitUid,
    'date': date.key,
    'level_at_completion': levelAtCompletion,
  };

  @override
  HabitCompletion withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => HabitCompletion(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    habitUid: habitUid,
    date: date,
    levelAtCompletion: levelAtCompletion,
  );

  static HabitCompletion fromRow(Map<String, dynamic> row) => HabitCompletion(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    habitUid: row['habit_uid'] as String? ?? '',
    date: LocalDate.tryParse(row['date'] as String?) ?? LocalDate(1970, 1, 1),
    levelAtCompletion: (row['level_at_completion'] as int?) ?? 1,
  );
}
