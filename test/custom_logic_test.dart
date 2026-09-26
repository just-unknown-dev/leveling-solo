import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/custom/data/quest.dart';
import 'package:leveling_solo/features/custom/data/quest_milestone.dart';

void main() {
  const meta = (
    ownerUid: 'u',
    createdAt: '2026-09-25T00:00:00Z',
    updatedAt: '2026-09-25T00:00:00Z',
  );

  test('quests round-trip, including completion', () {
    final quest = Quest(
      uid: 'q-1',
      ownerUid: meta.ownerUid,
      createdAt: meta.createdAt,
      updatedAt: meta.updatedAt,
      title: 'Marathon',
      level: 5,
      completedOn: LocalDate(2026, 9, 25),
    );
    final back = Quest.fromRow({...quest.toMap(), 'id': 1});
    expect(back.isCompleted, isTrue);
    expect(back.toMap(), quest.toMap());
    expect(back.copyWith(clearCompleted: true).isCompleted, isFalse);
  });

  test('milestones round-trip and belong to a quest level', () {
    final milestone = QuestMilestone(
      uid: 'm-1',
      ownerUid: meta.ownerUid,
      createdAt: meta.createdAt,
      updatedAt: meta.updatedAt,
      questUid: 'q-1',
      level: 3,
      title: '10 km run',
    );
    final back = QuestMilestone.fromRow({...milestone.toMap(), 'id': 2});
    expect(back.level, 3);
    expect(back.completed, isFalse);
    expect(back.toMap(), milestone.toMap());

    final done = back.copyWith(completedOn: LocalDate(2026, 9, 25));
    expect(done.completed, isTrue);
    expect(done.copyWith(clearCompleted: true).completed, isFalse);
  });

  test('boolean columns accept the engine\'s loose encodings', () {
    for (final raw in [true, 1, '1', 'true']) {
      final quest = Quest.fromRow({
        'uid': 'q',
        'created_at': meta.createdAt,
        'updated_at': meta.updatedAt,
        'title': 'x',
        'archived': raw,
      });
      expect(quest.archived, isTrue, reason: '$raw');
    }
  });
}
