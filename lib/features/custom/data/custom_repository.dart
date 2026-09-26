import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/app_database.dart';
import '../../../core/data/database/sync_record.dart';
import '../../../core/data/database/sync_table.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/xp_engine.dart';
import 'custom_table.dart';
import 'quest.dart';
import 'quest_milestone.dart';

/// Data access for custom quests and their milestones.
class CustomRepository implements SyncableRepository, XpSourceProvider {
  CustomRepository(this._appDb);

  final AppDatabase _appDb;
  final SyncTable<Quest> _quests = SyncTable(
    QuestTable(),
    collection: 'quests',
    xpDates: (q) => [?q.completedOn],
  );
  final SyncTable<QuestMilestone> _milestones = SyncTable(
    QuestMilestoneTable(),
    collection: 'quest_milestones',
    xpDates: (m) => [?m.completedOn],
    indexes: [
      ['quest_uid'],
      ['completed_on'],
    ],
  );

  Future<void> ensureSchema() async {
    await _quests.create(_appDb.db);
    await _milestones.create(_appDb.db);
  }

  Future<List<Quest>> quests({required bool archived}) => _quests.live(
    _appDb.db,
    where: 'archived = ${archived ? 'TRUE' : 'FALSE'}',
    orderBy: 'created_at',
    descending: true,
  );

  /// All live milestones of [questUids], grouped by quest uid.
  Future<Map<String, List<QuestMilestone>>> milestonesFor(
    Iterable<String> questUids,
  ) async {
    final uids = questUids.toList();
    final result = {for (final uid in uids) uid: <QuestMilestone>[]};
    if (uids.isEmpty) return result;
    final rows = await _milestones.live(
      _appDb.db,
      where: 'quest_uid IN (${uids.map(sqlString).join(', ')})',
      orderBy: 'created_at',
    );
    for (final row in rows) {
      result[row.questUid]?.add(row);
    }
    return result;
  }

  Future<Quest> insertQuest(Quest quest) => _quests.insert(_appDb.db, quest);

  Future<void> updateQuest(Quest quest) => _quests.update(_appDb.db, quest);

  Future<QuestMilestone> insertMilestone(QuestMilestone milestone) =>
      _milestones.insert(_appDb.db, milestone);

  Future<void> updateMilestone(QuestMilestone milestone) =>
      _milestones.update(_appDb.db, milestone);

  Future<void> deleteMilestone(String uid, String nowIso) =>
      _milestones.softDelete(_appDb.db, uid, nowIso);

  /// Undoes [deleteMilestone]. Returns the days whose XP must be re-derived
  /// (empty when there was nothing to restore).
  Future<Set<LocalDate>> restoreMilestone(String uid, String nowIso) =>
      _milestones.restoreXpDates(_appDb.db, uid, nowIso);

  /// Tombstones [quest] and all its milestones.
  Future<void> deleteQuest(Quest quest, String nowIso) async {
    final milestones = await milestonesFor([quest.uid]);
    for (final milestone in milestones[quest.uid]!) {
      await _milestones.softDelete(_appDb.db, milestone.uid, nowIso);
    }
    await _quests.softDelete(_appDb.db, quest.uid, nowIso);
  }

  /// When the quest [uid] was deleted; `null` while it is live (or unknown).
  Future<String?> questDeletedAt(String uid) async =>
      (await _quests.byUid(_appDb.db, uid, includeDeleted: true))?.deletedAt;

  /// Undoes [deleteQuest]: revives the quest and the milestones deleted with
  /// it (milestones deleted earlier on their own stay deleted). Its level
  /// events are restored separately (`LevelEventRepository.restoreForSubject`).
  ///
  /// Not to be confused with un-archiving, which is the quest's `archived`
  /// field (see [updateQuest]). Returns the days whose XP must be re-derived.
  Future<Set<LocalDate>> restoreQuest(String uid, String nowIso) async {
    final quest = await _quests.byUid(_appDb.db, uid, includeDeleted: true);
    final deletedAt = quest?.deletedAt;
    if (deletedAt == null) return {};
    final dates = <LocalDate>{};
    for (final milestone in await _milestones.deleted(
      _appDb.db,
      where:
          'quest_uid = ${sqlString(uid)} AND '
          'deleted_at = ${sqlString(deletedAt)}',
    )) {
      dates.addAll(
        await _milestones.restoreXpDates(_appDb.db, milestone.uid, nowIso),
      );
    }
    dates.addAll(await _quests.restoreXpDates(_appDb.db, uid, nowIso));
    return dates;
  }

  @override
  Future<List<XpSource>> xpSourcesOn(LocalDate date) async {
    final key = sqlString(date.key);
    return [
      for (final milestone in await _milestones.live(
        _appDb.db,
        where: 'completed_on = $key',
      ))
        MilestoneSource(milestoneUid: milestone.uid, date: date),
      for (final quest in await _quests.live(
        _appDb.db,
        where: 'completed_on = $key',
      ))
        QuestCompletionSource(questUid: quest.uid, date: date),
    ];
  }

  late final Map<String, SyncTable<SyncRecord>> _syncTables = {
    'quests': _quests,
    'quest_milestones': _milestones,
  };

  @override
  List<String> get pullCollections => _syncTables.keys.toList();

  @override
  Future<Set<LocalDate>?> applyRemote(
    String collection,
    Map<String, dynamic> data,
  ) => _syncTables[collection]?.applyRemote(_appDb.db, data) ?? Future.value();

  @override
  Future<List<SyncPush>> collectPending() async => [
    ...await _quests.pending(_appDb.db),
    ...await _milestones.pending(_appDb.db),
  ];
}
