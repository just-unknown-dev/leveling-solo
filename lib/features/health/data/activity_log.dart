import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/sync_record.dart';
import '../domain/health_framework.dart';

/// A logged physical-activity session.
class ActivityLog extends SyncRecord {
  const ActivityLog({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.type,
    this.title = '',
    required this.durationMinutes,
    this.intensity = Intensity.moderate,
    this.levelAtLog = 1,
    this.notes = '',
    required this.date,
  });

  final ActivityType type;
  final String title;
  final int durationMinutes;
  final Intensity intensity;
  final int levelAtLog;
  final String notes;
  final LocalDate date;

  /// Whether this session counts toward level progress and earns XP.
  bool get isQualifying => ActivityRules.isQualifying(durationMinutes);

  String get label => title.trim().isEmpty ? type.title : title.trim();

  ActivityLogSource toXpSource() => ActivityLogSource(
    activityUid: uid,
    minutes: durationMinutes,
    activityLevel: levelAtLog,
    date: date,
  );

  @override
  Map<String, dynamic> get fields => {
    'type': type.name,
    'title': title,
    'duration_minutes': durationMinutes,
    'intensity': intensity.name,
    'level_at_log': levelAtLog,
    'notes': notes,
    'date': date.key,
  };

  @override
  ActivityLog withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => ActivityLog(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    type: type,
    title: title,
    durationMinutes: durationMinutes,
    intensity: intensity,
    levelAtLog: levelAtLog,
    notes: notes,
    date: date,
  );

  static ActivityLog fromRow(Map<String, dynamic> row) => ActivityLog(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    type: ActivityType.fromName(row['type'] as String? ?? 'other'),
    title: row['title'] as String? ?? '',
    durationMinutes: (row['duration_minutes'] as int?) ?? 0,
    intensity: Intensity.fromName(row['intensity'] as String? ?? 'moderate'),
    levelAtLog: (row['level_at_log'] as int?) ?? 1,
    notes: row['notes'] as String? ?? '',
    date: LocalDate.tryParse(row['date'] as String?) ?? LocalDate(1970, 1, 1),
  );
}
