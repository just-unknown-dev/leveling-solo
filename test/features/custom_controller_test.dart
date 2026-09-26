import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/custom/data/quest.dart';
import 'package:leveling_solo/features/custom/state/custom_controller.dart';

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

  group('undo', () {
    test(
      'a deleted quest comes back with its milestones, levels and XP',
      () async {
        final quest = await addQuest(['Chords']);
        await finishCurrentLevel(quest);
        await h.custom.levelUpQuest(quest);
        await h.custom.addMilestone(h.custom.questByUid(quest.uid)!, 'Solos');
        expect(h.totalXp, 110);

        await h.custom.deleteQuest(h.custom.questByUid(quest.uid)!);
        expect(h.custom.questByUid(quest.uid), isNull);
        expect(h.totalXp, 0);

        await h.custom.restoreQuest(quest.uid);
        final back = h.custom.questByUid(quest.uid)!;
        expect(back.level, 2);
        expect(h.custom.activeQuests.value, [
          isA<Quest>().having((q) => q.uid, 'uid', quest.uid),
        ]);
        expect(h.custom.pastMilestones(back).map((m) => m.title), ['Chords']);
        expect(h.custom.currentMilestones(back).map((m) => m.title), ['Solos']);
        expect(h.totalXp, 110, reason: 'milestone XP and the level-up return');

        // Restoring twice changes nothing.
        await h.custom.restoreQuest(quest.uid);
        expect(h.totalXp, 110);
      },
    );

    test('restoring a quest keeps milestones deleted on their own', () async {
      final quest = await addQuest(['Chords', 'Strumming']);
      final chords = h.custom.currentMilestones(quest).first;
      await h.custom.toggleMilestone(chords);
      await h.custom.deleteMilestone(
        h.custom.currentMilestones(quest).firstWhere((m) => m.completed),
      );
      h.advanceMinutes(1);

      await h.custom.deleteQuest(h.custom.questByUid(quest.uid)!);
      await h.custom.restoreQuest(quest.uid);

      final back = h.custom.questByUid(quest.uid)!;
      expect(h.custom.currentMilestones(back).map((m) => m.title), [
        'Strumming',
      ]);
      expect(h.totalXp, 0);
    });

    test('a deleted milestone comes back with its XP', () async {
      final quest = await addQuest(['Chords', 'Strumming']);
      await h.custom.toggleMilestone(h.custom.currentMilestones(quest).first);
      final done = h.custom.currentMilestones(quest).first;
      expect(h.totalXp, 10);

      await h.custom.deleteMilestone(done);
      expect(h.custom.currentMilestones(quest), hasLength(1));
      expect(h.totalXp, 0);

      await h.custom.restoreMilestone(done);
      final milestones = h.custom.currentMilestones(quest);
      expect(milestones.map((m) => m.title), ['Chords', 'Strumming']);
      expect(milestones.first.completed, isTrue);
      expect(h.totalXp, 10);
    });

    test('a milestone of a deleted quest is not restored', () async {
      final quest = await addQuest(['Chords']);
      await h.custom.toggleMilestone(h.custom.currentMilestones(quest).single);
      final done = h.custom.currentMilestones(quest).single;
      await h.custom.deleteMilestone(done);
      await h.custom.deleteQuest(h.custom.questByUid(quest.uid)!);

      await h.custom.restoreMilestone(done);
      expect(h.totalXp, 0);
    });

    test('unarchiving moves a quest back to the active list', () async {
      final quest = await addQuest(['Chords']);
      await h.custom.archiveQuest(quest);
      expect(h.custom.activeQuests.value, isEmpty);
      expect(h.custom.archivedQuests.value.single.uid, quest.uid);
      expect(h.custom.isEditable(h.custom.questByUid(quest.uid)!), isFalse);

      await h.custom.unarchiveQuest(h.custom.questByUid(quest.uid)!);
      expect(h.custom.archivedQuests.value, isEmpty);
      expect(h.custom.activeQuests.value.single.uid, quest.uid);
      expect(h.custom.isEditable(h.custom.questByUid(quest.uid)!), isTrue);
    });
  });

  test('a level holds at most ten milestones', () async {
    const max = CustomController.maxMilestonesPerLevel;
    final quest = await addQuest([
      for (var i = 1; i <= max + 2; i++) 'Step $i',
      '   ',
    ]);
    expect(h.custom.currentMilestones(quest), hasLength(max));
    expect(h.custom.canAddMilestone(quest), isFalse);

    await h.custom.addMilestone(quest, 'One more');
    expect(h.custom.currentMilestones(quest), hasLength(max));

    await h.custom.deleteMilestone(h.custom.currentMilestones(quest).last);
    expect(h.custom.canAddMilestone(quest), isTrue);
    await h.custom.addMilestone(quest, 'One more');
    expect(h.custom.currentMilestones(quest).last.title, 'One more');
  });
}
