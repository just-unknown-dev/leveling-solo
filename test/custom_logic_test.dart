import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/custom/data/quest.dart';
import 'package:leveling_solo/features/custom/data/quest_milestone.dart';

void main() {
  group('Quest.copyWith', () {
    test('updates selected fields and preserves the rest', () {
      final quest = Quest(
        id: 1,
        title: 'Learn piano',
        description: 'Practice daily',
        level: 2,
      );

      final updated = quest.copyWith(level: 3, archived: true, synced: false);

      expect(updated.id, 1);
      expect(updated.title, 'Learn piano');
      expect(updated.level, 3);
      expect(updated.archived, isTrue);
    });
  });

  group('Quest.fromRow', () {
    test('coerces loose boolean database values', () {
      final quest = Quest.fromRow({
        'id': 9,
        'title': 'Launch app',
        'description': 'Ship v1',
        'level': 4,
        'archived': 1,
        'synced': 'true',
      });

      expect(quest.archived, isTrue);
      expect(quest.synced, isTrue);
      expect(quest.level, 4);
    });
  });

  group('QuestMilestone.copyWith', () {
    test('toggles completion while preserving quest id', () {
      final milestone = QuestMilestone(id: 3, questId: 4, title: 'First draft');

      final updated = milestone.copyWith(completed: true, synced: false);

      expect(updated.id, 3);
      expect(updated.questId, 4);
      expect(updated.completed, isTrue);
    });

    test('updates title while preserving completion state', () {
      final milestone = QuestMilestone(
        id: 7,
        questId: 4,
        title: 'Old name',
        completed: true,
      );

      final updated = milestone.copyWith(title: 'New name', synced: false);

      expect(updated.id, 7);
      expect(updated.questId, 4);
      expect(updated.title, 'New name');
      expect(updated.completed, isTrue);
    });
  });

  group('QuestMilestone.fromRow', () {
    test('coerces loose boolean database values', () {
      final milestone = QuestMilestone.fromRow({
        'id': 6,
        'quest_id': 2,
        'title': 'Publish outline',
        'completed': '1',
        'synced': true,
      });

      expect(milestone.questId, 2);
      expect(milestone.completed, isTrue);
      expect(milestone.synced, isTrue);
    });
  });
}
