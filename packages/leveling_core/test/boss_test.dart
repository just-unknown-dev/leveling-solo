import 'dart:math';

import 'package:leveling_core/leveling_core.dart';
import 'package:test/test.dart';

final IsoWeek week = IsoWeek(2026, 39); // Mon 2026-09-21 .. Sun 2026-09-27
final LocalDate monday = week.monday;

LedgerEntry entry(String id, LocalDate date, {int amount = 10}) => LedgerEntry(
  id: id,
  source: 'test/$id',
  category: XpCategory.habits,
  amount: amount,
  date: date,
  policyVersion: 1,
);

LedgerEntry habitOn(String uid, LocalDate date) =>
    entry('habit_complete:$uid:${date.key}', date);

/// Three habit completions: exactly one day's cap (30).
List<LedgerEntry> fullDay(LocalDate date) => [
  for (final uid in ['a', 'b', 'c']) habitOn(uid, date),
];

void main() {
  group('BossCatalog', () {
    test('four bosses with 100 HP', () {
      expect(BossCatalog.all.map((b) => b.id), BossId.values);
      expect(BossCatalog.all.every((b) => b.maxHp == 100), isTrue);
    });

    test('rotates weekly by (year * 53 + week) % 4', () {
      expect(BossCatalog.forWeek(week).id, BossId.doomscrollWisp);
      expect(BossCatalog.forWeek(week.next).id, BossId.clutterGolem);
      final month = [
        for (var w = week, i = 0; i < 4; w = w.next, i++)
          BossCatalog.forWeek(w).id,
      ];
      expect(month.toSet(), BossId.values.toSet());
      for (final w in [IsoWeek(2026, 53), IsoWeek(2027, 1), IsoWeek(2020, 5)]) {
        expect(
          BossCatalog.forWeek(w),
          BossCatalog.all[(w.year * 53 + w.week) % 4],
        );
      }
      // 53-week years hand over seamlessly.
      expect(BossCatalog.forWeek(IsoWeek(2026, 53)).id, BossId.impulseImp);
      expect(BossCatalog.forWeek(IsoWeek(2027, 1)).id, BossId.snoozeSlime);
    });
  });

  group('BossPolicy', () {
    test('damage by ledger entry kind', () {
      const policy = BossPolicy.v1;
      int damage(String id) => policy.damageFor(entry(id, monday));
      expect(damage('habit_complete:h:2026-09-21'), 10);
      expect(damage('activity:a'), 8);
      expect(damage('milestone:m'), 10);
      expect(damage('food:f'), 4);
      expect(damage('txn:t'), 4);
      expect(damage('level:habit:h:2'), 15);
      expect(damage('quest_complete:q'), 25);
      expect(damage('mystery:x'), 0);
      expect(policy.damageFor(entry('food:f', monday, amount: 0)), 0);
      expect(policy.dailyCap, 30);
    });
  });

  group('deriveBoss', () {
    final wednesday = monday.addDays(2);

    test('a quiet week: full HP, no hits', () {
      final state = deriveBoss(week, const [], today: wednesday);
      expect(state.hp, 100);
      expect(state.hits, isEmpty);
      expect(state.defeated, isFalse);
      expect(state.defeatedOn, isNull);
      expect(state.escaped, isFalse);
      expect(state.boss, BossCatalog.forWeek(week));
    });

    test('caps damage per day', () {
      final state = deriveBoss(week, [
        for (final uid in ['a', 'b', 'c', 'd', 'e']) habitOn(uid, monday),
      ], today: wednesday);
      expect(state.hp, 70);
      expect(state.hits.map((h) => h.damage), [10, 10, 10]);
      expect(state.damageDealt, 30);
    });

    test('the last hit of a day is trimmed to the cap', () {
      final state = deriveBoss(week, [
        entry('level:habit:h:2', monday),
        entry('quest_complete:q', monday),
      ], today: wednesday);
      expect(state.hits.map((h) => (h.id, h.damage)), [
        ('level:habit:h:2', 15),
        ('quest_complete:q', 15),
      ]);
      expect(state.hp, 70);
    });

    test('at most two food and two transaction entries count per day', () {
      final state = deriveBoss(week, [
        for (var i = 0; i < 5; i++) entry('food:f$i', monday),
        for (var i = 0; i < 3; i++) entry('txn:t$i', monday),
        for (var i = 0; i < 3; i++) entry('food:g$i', monday.addDays(1)),
      ], today: wednesday);
      expect(state.hits.map((h) => h.id), [
        'food:f0',
        'food:f1',
        'txn:t0',
        'txn:t1',
        'food:g0',
        'food:g1',
      ]);
      expect(state.hp, 100 - 6 * 4);
    });

    test('defeated on the day HP reaches 0; later damage is ignored', () {
      final thursday = monday.addDays(3);
      final state = deriveBoss(week, [
        ...fullDay(monday),
        ...fullDay(monday.addDays(1)),
        ...fullDay(monday.addDays(2)),
        habitOn('a', thursday),
        habitOn('b', thursday),
        ...fullDay(monday.addDays(4)),
      ], today: week.sunday.addDays(3));
      expect(state.hp, 0);
      expect(state.defeated, isTrue);
      expect(state.defeatedOn, thursday);
      expect(state.escaped, isFalse);
      expect(state.hits.last.date, thursday);
      expect(state.hits.fold(0, (s, h) => s + h.damage), 100);
    });

    test('the killing blow is trimmed to the remaining HP', () {
      final state = deriveBoss(week, [
        ...fullDay(monday),
        ...fullDay(monday.addDays(1)),
        ...fullDay(monday.addDays(2)),
        entry('quest_complete:q', monday.addDays(3)),
      ], today: wednesday);
      expect(state.hits.last.damage, 10);
      expect(state.defeatedOn, monday.addDays(3));
    });

    test('escapes once the week is over without a defeat', () {
      final entries = fullDay(monday);
      expect(deriveBoss(week, entries, today: week.sunday).escaped, isFalse);
      final after = deriveBoss(week, entries, today: week.sunday.addDays(1));
      expect(after.escaped, isTrue);
      expect(after.hp, 70);
    });

    test('ignores entries outside the week', () {
      final state = deriveBoss(week, [
        habitOn('x', monday.addDays(-1)),
        habitOn('y', week.sunday.addDays(1)),
        habitOn('z', week.sunday),
      ], today: wednesday);
      expect(state.hits.map((h) => h.id), ['habit_complete:z:2026-09-27']);
    });

    test('counts each ledger id once', () {
      final e = habitOn('a', monday);
      final state = deriveBoss(week, [
        e,
        e,
        e.withAuthority(XpAuthority.server),
      ], today: wednesday);
      expect(state.hits, hasLength(1));
      expect(state.hp, 90);
    });

    test('is independent of input order', () {
      final entries = [
        for (var d = 0; d < 7; d++) ...[
          habitOn('h', monday.addDays(d)),
          entry('food:a$d', monday.addDays(d)),
          entry('food:b$d', monday.addDays(d)),
          entry('food:c$d', monday.addDays(d)),
          entry('activity:x$d', monday.addDays(d)),
          entry('txn:t$d', monday.addDays(d)),
        ],
        entry('quest_complete:q', monday.addDays(5)),
        entry('level:quest:q:5', monday.addDays(5)),
      ];
      final expected = deriveBoss(week, entries, today: wednesday);
      final random = Random(11);
      for (var i = 0; i < 20; i++) {
        final state = deriveBoss(
          week,
          [...entries]..shuffle(random),
          today: wednesday,
        );
        expect(state.hits, expected.hits);
        expect(state.hp, expected.hp);
        expect(state.defeatedOn, expected.defeatedOn);
      }
      expect(expected.defeated, isTrue);
    });

    test('works on a ledger derived from real sources', () {
      final ledger = deriveLedger([
        HabitCompletionSource(habitUid: 'h1', habitLevel: 2, date: monday),
        ActivityLogSource(
          activityUid: 'short',
          minutes: 5,
          activityLevel: 1,
          date: monday,
        ),
        ActivityLogSource(
          activityUid: 'run',
          minutes: 30,
          activityLevel: 1,
          date: monday,
        ),
        FoodLogSource(entryUid: 'f1', date: monday),
        MilestoneSource(milestoneUid: 'm1', date: monday.addDays(1)),
      ], today: wednesday);
      final state = deriveBoss(week, ledger, today: wednesday);
      // The 5-minute session earned no XP, so it deals no damage either.
      expect(state.hits.map((h) => (h.id, h.damage)), [
        ('activity:run', 8),
        ('food:f1', 4),
        ('habit_complete:h1:2026-09-21', 10),
        ('milestone:m1', 10),
      ]);
      expect(state.hp, 68);
    });
  });
}
