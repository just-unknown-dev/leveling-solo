import 'package:just_signals/just_signals.dart';

import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/life_category.dart';
import '../../../core/leveling/xp_engine.dart';
import '../data/custom_repository.dart';
import '../data/quest.dart';
import '../data/quest_milestone.dart';

/// Reactive controller for user-defined quests and their milestones.
class CustomController {
  CustomController({
    required CustomRepository repository,
    required XpEngine xpEngine,
    required SyncService sync,
  }) : _repo = repository,
       _xp = xpEngine,
       _sync = sync;

  final CustomRepository _repo;
  final XpEngine _xp;
  final SyncService _sync;

  final Signal<List<Quest>> activeQuests = Signal<List<Quest>>([]);
  final Signal<List<Quest>> archivedQuests = Signal<List<Quest>>([]);
  final Signal<Map<int, List<QuestMilestone>>> milestonesByQuest =
      Signal<Map<int, List<QuestMilestone>>>({});
  final Signal<bool> loading = Signal<bool>(false);

  int get activeQuestCount => activeQuests.value.length;

  int get completedMilestoneCount => milestonesByQuest.value.values
      .expand((items) => items)
      .where((item) => item.completed)
      .length;

  Future<void> load() async {
    loading.value = true;
    await _refresh();
    loading.value = false;
  }

  Future<void> _refresh() async {
    final active = await _repo.activeQuests();
    final archived = await _repo.archivedQuests();
    final map = <int, List<QuestMilestone>>{};
    for (final quest in [...active, ...archived]) {
      if (quest.id == null) continue;
      map[quest.id!] = await _repo.milestonesForQuest(quest.id!);
    }
    activeQuests.value = active;
    archivedQuests.value = archived;
    milestonesByQuest.value = map;
  }

  Quest? questById(int questId) {
    for (final quest in [...activeQuests.value, ...archivedQuests.value]) {
      if (quest.id == questId) return quest;
    }
    return null;
  }

  List<QuestMilestone> milestonesForQuest(int questId) =>
      milestonesByQuest.value[questId] ?? const [];

  double completionFraction(int questId) {
    final milestones = milestonesForQuest(questId);
    if (milestones.isEmpty) return 0;
    final completed = milestones.where((m) => m.completed).length;
    return (completed / milestones.length).clamp(0, 1).toDouble();
  }

  int completedForQuest(int questId) =>
      milestonesForQuest(questId).where((m) => m.completed).length;

  Future<void> addQuest(Quest quest, List<String> milestones) async {
    final inserted = await _repo.addQuest(quest);
    if (inserted.id != null) {
      for (final title in milestones.where((item) => item.trim().isNotEmpty)) {
        await _repo.addMilestone(
          QuestMilestone(questId: inserted.id!, title: title.trim()),
        );
      }
    }
    await _refresh();
    _unawaitedSync();
  }

  Future<void> updateQuest(Quest quest) async {
    if (quest.id == null) return;
    await _repo.updateQuest(quest.copyWith(synced: false));
    await _refresh();
    _unawaitedSync();
  }

  Future<void> addMilestone(int questId, String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    await _repo.addMilestone(QuestMilestone(questId: questId, title: trimmed));
    await _refresh();
    _unawaitedSync();
  }

  Future<void> renameMilestone(QuestMilestone milestone, String title) async {
    final trimmed = title.trim();
    if (milestone.id == null || trimmed.isEmpty || trimmed == milestone.title) {
      return;
    }
    await _repo.updateMilestone(
      milestone.copyWith(title: trimmed, synced: false),
    );
    await _refresh();
    _unawaitedSync();
  }

  Future<void> deleteMilestone(QuestMilestone milestone) async {
    if (milestone.id == null) return;
    await _repo.deleteMilestone(milestone.id!);
    await _refresh();
    _unawaitedSync();
  }

  Future<void> toggleMilestone(QuestMilestone milestone) async {
    final updated = milestone.copyWith(
      completed: !milestone.completed,
      synced: false,
    );
    await _repo.updateMilestone(updated);
    if (!milestone.completed && updated.completed) {
      await _xp.award(10, category: LifeCategory.custom);
    }
    await _refresh();
    _unawaitedSync();
  }

  Future<void> levelUpQuest(Quest quest) async {
    final next = quest.level + 1;
    await _repo.updateQuest(quest.copyWith(level: next, synced: false));
    await _xp.award(50 * next, category: LifeCategory.custom);
    await _refresh();
    _unawaitedSync();
  }

  Future<void> archiveQuest(Quest quest) async {
    await _repo.updateQuest(quest.copyWith(archived: true, synced: false));
    await _refresh();
    _unawaitedSync();
  }

  Future<void> restoreQuest(Quest quest) async {
    await _repo.updateQuest(quest.copyWith(archived: false, synced: false));
    await _refresh();
    _unawaitedSync();
  }

  Future<void> deleteQuest(Quest quest) async {
    if (quest.id == null) return;
    await _repo.deleteQuest(quest.id!);
    await _refresh();
    _unawaitedSync();
  }

  void _unawaitedSync() {
    _sync.pushAll();
  }
}
