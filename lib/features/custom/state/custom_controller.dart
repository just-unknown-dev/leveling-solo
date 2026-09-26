import 'dart:async';

import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/progress/level_event_repository.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/xp_engine.dart';
import '../data/custom_repository.dart';
import '../data/quest.dart';
import '../data/quest_milestone.dart';

/// Reactive controller for custom quests.
///
/// Each quest level has its own milestones; the quest levels up only when
/// all of them are done ([QuestRules]), and completes at the max level.
/// Every XP change goes through the ledger, so unchecking a milestone revokes
/// its XP and re-checking it cannot pay twice.
class CustomController {
  CustomController({
    required CustomRepository repository,
    required LevelEventRepository levels,
    required XpEngine xpEngine,
    required SyncService sync,
    required Clock clock,
    required UuidV7 uuid,
    required String Function() ownerUid,
  }) : _repo = repository,
       _levels = levels,
       _xp = xpEngine,
       _sync = sync,
       _clock = clock,
       _uuid = uuid,
       _ownerUid = ownerUid;

  final CustomRepository _repo;
  final LevelEventRepository _levels;
  final XpEngine _xp;
  final SyncService _sync;
  final Clock _clock;
  final UuidV7 _uuid;
  final String Function() _ownerUid;

  final Signal<List<Quest>> activeQuests = Signal<List<Quest>>([]);
  final Signal<List<Quest>> archivedQuests = Signal<List<Quest>>([]);
  final Signal<Map<String, List<QuestMilestone>>> milestonesByQuest =
      Signal<Map<String, List<QuestMilestone>>>({});
  final Signal<bool> loading = Signal<bool>(false);

  final Set<String> _inFlight = {};

  /// Most milestones one quest level can have.
  static const int maxMilestonesPerLevel = 10;

  LocalDate get _today => _clock.today();

  int get activeQuestCount => activeQuests.value.length;

  /// Completed milestones across active quests (all levels).
  int get completedMilestoneCount => activeQuests.value
      .expand((q) => milestonesByQuest.value[q.uid] ?? const <QuestMilestone>[])
      .where((m) => m.completed)
      .length;

  Quest? questByUid(String uid) {
    for (final quest in [...activeQuests.value, ...archivedQuests.value]) {
      if (quest.uid == uid) return quest;
    }
    return null;
  }

  /// Milestones of the quest's current level (the ones that can change).
  List<QuestMilestone> currentMilestones(Quest quest) =>
      (milestonesByQuest.value[quest.uid] ?? const [])
          .where((m) => m.level == quest.level)
          .toList();

  /// Milestones of earlier levels, newest level first.
  List<QuestMilestone> pastMilestones(Quest quest) =>
      (milestonesByQuest.value[quest.uid] ?? const [])
          .where((m) => m.level < quest.level)
          .toList()
        ..sort((a, b) => b.level.compareTo(a.level));

  double completionFraction(Quest quest) {
    final milestones = currentMilestones(quest);
    if (milestones.isEmpty) return 0;
    return milestones.where((m) => m.completed).length / milestones.length;
  }

  int completedAtCurrentLevel(Quest quest) =>
      currentMilestones(quest).where((m) => m.completed).length;

  bool canLevelUp(Quest quest) =>
      !quest.archived &&
      QuestRules.canLevelUp(
        level: quest.level,
        milestonesDone: currentMilestones(quest).map((m) => m.completed),
      );

  bool canComplete(Quest quest) =>
      !quest.archived &&
      !quest.isCompleted &&
      QuestRules.canComplete(
        level: quest.level,
        milestonesDone: currentMilestones(quest).map((m) => m.completed),
      );

  /// Whether the current level's milestones can still be edited.
  bool isEditable(Quest quest) => !quest.archived && !quest.isCompleted;

  /// Whether another milestone fits into the quest's current level.
  bool canAddMilestone(Quest quest) =>
      isEditable(quest) &&
      currentMilestones(quest).length < maxMilestonesPerLevel;

  Future<void> load() async {
    loading.value = true;
    try {
      final active = await _repo.quests(archived: false);
      final archived = await _repo.quests(archived: true);
      final milestones = await _repo.milestonesFor([
        ...active.map((q) => q.uid),
        ...archived.map((q) => q.uid),
      ]);
      activeQuests.value = active;
      archivedQuests.value = archived;
      milestonesByQuest.value = milestones;
    } finally {
      loading.value = false;
    }
  }

  /// Creates a quest with its level-1 [milestones] (blank titles are
  /// skipped; at most [maxMilestonesPerLevel] are kept).
  Future<void> addQuest({
    required String title,
    String description = '',
    List<String> milestones = const [],
  }) async {
    final now = _clock.nowUtcIso();
    final quest = await _repo.insertQuest(
      Quest(
        uid: _uuid.next(),
        ownerUid: _ownerUid(),
        createdAt: now,
        updatedAt: now,
        title: title.trim(),
        description: description.trim(),
      ),
    );
    final titles = milestones
        .map((m) => m.trim())
        .where((m) => m.isNotEmpty)
        .take(maxMilestonesPerLevel);
    for (final milestone in titles) {
      await _insertMilestone(quest, milestone);
    }
    await _afterChange();
  }

  Future<void> updateQuest(Quest edited) async {
    final current = questByUid(edited.uid);
    if (current == null) return;
    await _repo.updateQuest(
      current
          .copyWith(title: edited.title, description: edited.description)
          .withMeta(updatedAt: _clock.nowUtcIso()),
    );
    await _afterChange();
  }

  Future<void> addMilestone(Quest quest, String title) async {
    final trimmed = title.trim();
    final current = questByUid(quest.uid);
    if (trimmed.isEmpty || current == null || !canAddMilestone(current)) {
      return;
    }
    await _insertMilestone(current, trimmed);
    await _afterChange();
  }

  Future<void> renameMilestone(QuestMilestone milestone, String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty || trimmed == milestone.title) return;
    if (!_isCurrent(milestone)) return;
    await _repo.updateMilestone(
      milestone
          .copyWith(title: trimmed)
          .withMeta(updatedAt: _clock.nowUtcIso()),
    );
    await _afterChange();
  }

  Future<void> deleteMilestone(QuestMilestone milestone) async {
    if (!_isCurrent(milestone)) return;
    await _repo.deleteMilestone(milestone.uid, _clock.nowUtcIso());
    await _afterChange(xpDates: [?milestone.completedOn]);
  }

  /// Undoes [deleteMilestone], giving back the XP the milestone had earned.
  /// Does nothing once its quest is gone.
  Future<void> restoreMilestone(QuestMilestone milestone) async {
    if (questByUid(milestone.questUid) == null) return;
    final dates = await _repo.restoreMilestone(
      milestone.uid,
      _clock.nowUtcIso(),
    );
    await _afterChange(xpDates: dates);
  }

  /// Checks or unchecks a milestone of the current level.
  Future<void> toggleMilestone(QuestMilestone milestone) =>
      _guard(milestone.uid, () async {
        if (!_isCurrent(milestone)) return;
        final now = _clock.nowUtcIso();
        final updated = milestone.completed
            ? milestone.copyWith(clearCompleted: true)
            : milestone.copyWith(completedOn: _today);
        await _repo.updateMilestone(updated.withMeta(updatedAt: now));
        await _afterChange(xpDates: [?milestone.completedOn, _today]);
      });

  /// Moves the quest to its next level once every current milestone is done.
  Future<void> levelUpQuest(Quest quest) => _guard(quest.uid, () async {
    final current = questByUid(quest.uid);
    if (current == null || !canLevelUp(current)) return;
    final next = current.level + 1;
    final now = _clock.nowUtcIso();
    await _repo.updateQuest(
      current.copyWith(level: next).withMeta(updatedAt: now),
    );
    await _levels.record(
      domain: LevelDomain.quest,
      subjectUid: current.uid,
      level: next,
      date: _today,
      nowIso: now,
    );
    await _afterChange(xpDates: [_today]);
  });

  /// Finishes a max-level quest whose last milestones are all done.
  Future<void> completeQuest(Quest quest) => _guard(quest.uid, () async {
    final current = questByUid(quest.uid);
    if (current == null || !canComplete(current)) return;
    await _repo.updateQuest(
      current
          .copyWith(completedOn: _today)
          .withMeta(updatedAt: _clock.nowUtcIso()),
    );
    await _afterChange(xpDates: [_today]);
  });

  Future<void> archiveQuest(Quest quest) => _setArchived(quest, true);

  /// Brings an archived quest back to the active list.
  Future<void> unarchiveQuest(Quest quest) => _setArchived(quest, false);

  Future<void> _setArchived(Quest quest, bool archived) async {
    final current = questByUid(quest.uid);
    if (current == null) return;
    await _repo.updateQuest(
      current
          .copyWith(archived: archived)
          .withMeta(updatedAt: _clock.nowUtcIso()),
    );
    await _afterChange();
  }

  /// Deletes the quest, its milestones and level-ups — and the XP they earned.
  Future<void> deleteQuest(Quest quest) async {
    final current = questByUid(quest.uid);
    if (current == null) return;
    final now = _clock.nowUtcIso();
    final dates = <LocalDate>{
      for (final m in milestonesByQuest.value[quest.uid] ?? <QuestMilestone>[])
        ?m.completedOn,
      ?current.completedOn,
    };
    await _repo.deleteQuest(current, now);
    dates.addAll(
      await _levels.deleteForSubject(LevelDomain.quest, quest.uid, nowIso: now),
    );
    await _afterChange(xpDates: dates);
  }

  /// Undoes [deleteQuest]: revives the quest with the milestones and
  /// level-ups deleted together with it, and gives their XP back.
  ///
  /// Not to be confused with [unarchiveQuest].
  Future<void> restoreQuest(String uid) => _guard(uid, () async {
    final deletedAt = await _repo.questDeletedAt(uid);
    if (deletedAt == null) return;
    final now = _clock.nowUtcIso();
    final dates = {
      ...await _repo.restoreQuest(uid, now),
      ...await _levels.restoreForSubject(
        LevelDomain.quest,
        uid,
        deletedAt: deletedAt,
        nowIso: now,
      ),
    };
    await _afterChange(xpDates: dates);
  });

  bool _isCurrent(QuestMilestone milestone) {
    final quest = questByUid(milestone.questUid);
    return quest != null && isEditable(quest) && milestone.level == quest.level;
  }

  Future<QuestMilestone> _insertMilestone(Quest quest, String title) {
    final now = _clock.nowUtcIso();
    return _repo.insertMilestone(
      QuestMilestone(
        uid: _uuid.next(),
        ownerUid: _ownerUid(),
        createdAt: now,
        updatedAt: now,
        questUid: quest.uid,
        level: quest.level,
        title: title,
      ),
    );
  }

  Future<void> _guard(String key, Future<void> Function() action) async {
    if (!_inFlight.add(key)) return;
    try {
      await action();
    } finally {
      _inFlight.remove(key);
    }
  }

  Future<void> _afterChange({Iterable<LocalDate> xpDates = const []}) async {
    await load();
    await _xp.reconcileDays(xpDates);
    unawaited(_sync.pushAll());
  }
}
