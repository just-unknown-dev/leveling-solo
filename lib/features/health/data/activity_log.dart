import 'package:just_database/just_database.dart';

import '../../../core/util/date_keys.dart';
import '../domain/health_framework.dart';
import 'food_entry.dart' show asDbBool;

/// A logged physical-activity session.
class ActivityLog extends DbRecord {
  ActivityLog({
    super.id,
    required this.type,
    this.title = '',
    required this.durationMinutes,
    this.intensity = Intensity.moderate,
    this.levelAtLog = 1,
    this.notes = '',
    String? date,
    String? createdAt,
    this.synced = false,
  }) : date = date ?? todayKey(),
       createdAt = createdAt ?? DateTime.now().toIso8601String();

  final ActivityType type;
  final String title;
  final int durationMinutes;
  final Intensity intensity;
  final int levelAtLog;
  final String notes;
  final String date; // yyyy-MM-dd
  final String createdAt;
  final bool synced;

  /// Whether this session counts toward activity level progress.
  bool get isQualifying =>
      HealthActivityFramework.isQualifyingSession(durationMinutes);

  String get label => title.trim().isEmpty ? type.title : title.trim();

  @override
  Map<String, dynamic> toMap() => {
    'type': type.name,
    'title': title,
    'duration_minutes': durationMinutes,
    'intensity': intensity.name,
    'level_at_log': levelAtLog,
    'notes': notes,
    'date': date,
    'created_at': createdAt,
    'synced': synced,
  };

  ActivityLog copyWith({
    int? id,
    ActivityType? type,
    String? title,
    int? durationMinutes,
    Intensity? intensity,
    int? levelAtLog,
    String? notes,
    String? date,
    String? createdAt,
    bool? synced,
  }) => ActivityLog(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    intensity: intensity ?? this.intensity,
    levelAtLog: levelAtLog ?? this.levelAtLog,
    notes: notes ?? this.notes,
    date: date ?? this.date,
    createdAt: createdAt ?? this.createdAt,
    synced: synced ?? this.synced,
  );

  static ActivityLog fromRow(Map<String, dynamic> row) => ActivityLog(
    id: row['id'] as int?,
    type: ActivityType.fromName(row['type'] as String? ?? 'other'),
    title: row['title'] as String? ?? '',
    durationMinutes: (row['duration_minutes'] as int?) ?? 0,
    intensity: Intensity.fromName(row['intensity'] as String? ?? 'moderate'),
    levelAtLog: (row['level_at_log'] as int?) ?? 1,
    notes: row['notes'] as String? ?? '',
    date: row['date'] as String?,
    createdAt: row['created_at'] as String?,
    synced: asDbBool(row['synced']),
  );
}
