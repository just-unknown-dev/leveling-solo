import '../../../core/data/database/app_database.dart';
import '../../../core/data/sync/sync_service.dart';
import 'custom_table.dart';
import 'quest.dart';
import 'quest_milestone.dart';

/// Data-access layer for custom quests and their milestones.
class CustomRepository implements SyncableRepository {
  CustomRepository(this._appDb);

  final AppDatabase _appDb;
  final QuestTable _quests = QuestTable();
  final QuestMilestoneTable _milestones = QuestMilestoneTable();

  Future<void> ensureSchema() async {
    await _quests.createTable(_appDb.db);
    await _milestones.createTable(_appDb.db);
  }

  Future<Quest> addQuest(Quest quest) => _quests.insert(_appDb.db, quest);

  Future<QuestMilestone> addMilestone(QuestMilestone milestone) =>
      _milestones.insert(_appDb.db, milestone);

  Future<List<Quest>> activeQuests() => _quests.findAll(
    _appDb.db,
    where: 'archived = FALSE',
    orderBy: 'created_at',
    descending: true,
  );

  Future<List<Quest>> archivedQuests() => _quests.findAll(
    _appDb.db,
    where: 'archived = TRUE',
    orderBy: 'created_at',
    descending: true,
  );

  Future<Quest?> questById(int id) => _quests.findById(_appDb.db, id);

  Future<List<QuestMilestone>> milestonesForQuest(int questId) => _milestones
      .findAll(_appDb.db, where: 'quest_id = $questId', orderBy: 'created_at');

  Future<void> deleteMilestone(int id) => _milestones.deleteById(_appDb.db, id);

  Future<void> deleteQuest(int id) async {
    await _milestones.deleteWhere(_appDb.db, 'quest_id = $id');
    await _quests.deleteById(_appDb.db, id);
  }

  Future<void> updateQuest(Quest quest) {
    if (quest.id == null) return Future.value();
    return _quests.updateWhere(_appDb.db, quest.toMap(), 'id = ${quest.id}');
  }

  Future<void> updateMilestone(QuestMilestone milestone) {
    if (milestone.id == null) return Future.value();
    return _milestones.updateWhere(
      _appDb.db,
      milestone.toMap(),
      'id = ${milestone.id}',
    );
  }

  Future<List<Quest>> unsyncedQuests() =>
      _quests.findAll(_appDb.db, where: 'synced = FALSE');

  Future<List<QuestMilestone>> unsyncedMilestones() =>
      _milestones.findAll(_appDb.db, where: 'synced = FALSE');

  Future<void> markQuestSynced(int id) =>
      _quests.updateWhere(_appDb.db, {'synced': true}, 'id = $id');

  Future<void> markMilestoneSynced(int id) =>
      _milestones.updateWhere(_appDb.db, {'synced': true}, 'id = $id');

  @override
  Future<List<SyncPush>> collectPending() async {
    final pushes = <SyncPush>[];
    for (final quest in await unsyncedQuests()) {
      if (quest.id == null) continue;
      pushes.add(
        SyncPush(
          collection: 'quests',
          docId: quest.id!.toString(),
          data: quest.toMap(),
          markSynced: () => markQuestSynced(quest.id!),
        ),
      );
    }
    for (final milestone in await unsyncedMilestones()) {
      if (milestone.id == null) continue;
      pushes.add(
        SyncPush(
          collection: 'quest_milestones',
          docId: milestone.id!.toString(),
          data: milestone.toMap(),
          markSynced: () => markMilestoneSynced(milestone.id!),
        ),
      );
    }
    return pushes;
  }
}
