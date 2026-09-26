import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/custom/data/quest.dart';

import '../support/harness.dart';

void main() {
  late Harness h;

  setUp(() async => h = await Harness.create());

  Future<Quest> addQuest(List<String> milestones) async {
    await h.custom.addQuest(title: 'Learn guitar', milestones: milestones);
    return h.custom.activeQuests.value.single;
  }

  Future<void> finishCurrentLevel(Quest quest) async {
    final current = h.custom.questByUid(quest.uid)!;
    for (final milestone in h.custom.currentMilestones(current)) {
      if (!milestone.completed) await h.custom.toggleMilestone(milestone);
    }
  }

  test('re-checking a milestone never pays twice', () async {
    final quest = await addQuest(['Chords']);
    final milestone = h.custom.currentMilestones(quest).single;

    await h.custom.toggleMilestone(milestone);
    expect(h.totalXp, 10);

    final checked = h.custom.currentMilestones(quest).single;
    await h.custom.toggleMilestone(checked);
    expect(h.totalXp, 0, reason: 'unchecking revokes');

    final unchecked = h.custom.currentMilestones(quest).single;
    await h.custom.toggleMilestone(unchecked);
    expect(h.totalXp, 10);
  });

  test('level up needs every milestone of the level done', () async {
    final quest = await addQuest(['Chords', 'Strumming']);
    await h.custom.levelUpQuest(quest);
    expect(h.custom.questByUid(quest.uid)!.level, 1);

    await finishCurrentLevel(quest);
    await h.custom.levelUpQuest(quest);
    final leveled = h.custom.questByUid(quest.uid)!;
    expect(leveled.level, 2);
    expect(h.totalXp, 20 + 100);

    // Level 2 starts empty, and old milestones are frozen.
    expect(h.custom.currentMilestones(leveled), isEmpty);
    expect(h.custom.canLevelUp(leveled), isFalse);
    await h.custom.toggleMilestone(h.custom.pastMilestones(leveled).first);
    expect(h.totalXp, 120);
  });

  test('a quest completes at level 5', () async {
    var quest = await addQuest(['Step 1']);
    for (var level = 1; level < QuestRules.maxLevel; level++) {
      await finishCurrentLevel(quest);
      await h.custom.levelUpQuest(quest);
      quest = h.custom.questByUid(quest.uid)!;
      await h.custom.addMilestone(quest, 'Step ${level + 1}');
    }
    expect(quest.level, 5);
    expect(h.custom.canComplete(quest), isFalse);

    await finishCurrentLevel(quest);
    await h.custom.completeQuest(quest);
    final done = h.custom.questByUid(quest.uid)!;
    expect(done.isCompleted, isTrue);
    expect(h.custom.isEditable(done), isFalse);
    // 5 milestones + level-ups 2..5 + completion bonus.
    expect(h.totalXp, 5 * 10 + (100 + 150 + 200 + 250) + 250);
  });

  test('deleting a quest revokes all the XP it earned', () async {
    final quest = await addQuest(['Chords']);
    await finishCurrentLevel(quest);
    await h.custom.levelUpQuest(quest);
    expect(h.totalXp, 110);

    await h.custom.deleteQuest(h.custom.questByUid(quest.uid)!);
    expect(h.custom.activeQuests.value, isEmpty);
    expect(h.totalXp, 0);
  });
}
