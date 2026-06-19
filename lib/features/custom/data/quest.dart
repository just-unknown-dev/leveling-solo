import 'package:just_database/just_database.dart';

/// A user-defined quest that can level up through custom milestones.
class Quest extends DbRecord {
  Quest({
    super.id,
    required this.title,
    this.description = '',
    this.level = 1,
    this.archived = false,
    String? createdAt,
    this.synced = false,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  final String title;
  final String description;
  final int level;
  final bool archived;
  final String createdAt;
  final bool synced;

  @override
  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'level': level,
    'archived': archived,
    'created_at': createdAt,
    'synced': synced,
  };

  Quest copyWith({
    int? id,
    String? title,
    String? description,
    int? level,
    bool? archived,
    String? createdAt,
    bool? synced,
  }) => Quest(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    level: level ?? this.level,
    archived: archived ?? this.archived,
    createdAt: createdAt ?? this.createdAt,
    synced: synced ?? this.synced,
  );

  static Quest fromRow(Map<String, dynamic> row) => Quest(
    id: row['id'] as int?,
    title: row['title'] as String? ?? '',
    description: row['description'] as String? ?? '',
    level: (row['level'] as int?) ?? 1,
    archived: asDbBool(row['archived']),
    createdAt: row['created_at'] as String?,
    synced: asDbBool(row['synced']),
  );
}

/// Coerces just_database's loosely-typed boolean values to a [bool].
bool asDbBool(dynamic value) =>
    value == true || value == 1 || value == '1' || value == 'true';
