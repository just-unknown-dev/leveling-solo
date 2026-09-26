import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:leveling_core/leveling_core.dart';
import 'package:test/test.dart';

final LocalDate today = LocalDate(2026, 9, 25);

HabitCompletionSource habit(
  String uid, {
  int level = 1,
  LocalDate? date,
  LocalDate? recordedOn,
}) => HabitCompletionSource(
  habitUid: uid,
  habitLevel: level,
  date: date ?? today,
  recordedOn: recordedOn,
);

/// A fixed, varied set of sources; its derived ledger is the golden contract
/// the future server implementation must reproduce exactly.
List<XpSource> fixtureSources() => [
  habit('h-01', level: 2),
  habit('h-01', level: 2), // duplicate event from a second device
  habit('h-02', level: 4, date: today.addDays(-1)),
  habit('h-03', date: today.addDays(-5), recordedOn: today), // backfilled
  habit('h-04', date: today.addDays(3)), // future-dated
  for (var i = 0; i < 8; i++) FoodLogSource(entryUid: 'f-0$i', date: today),
  ActivityLogSource(
    activityUid: 'a-01',
    minutes: 30,
    activityLevel: 2,
    date: today,
  ),
  ActivityLogSource(
    activityUid: 'a-02',
    minutes: 5,
    activityLevel: 2,
    date: today,
  ),
  for (var i = 0; i < 12; i++)
    TransactionLogSource(
      transactionUid: 't-${i.toString().padLeft(2, '0')}',
      date: today,
    ),
  MilestoneSource(milestoneUid: 'm-01', date: today),
  LevelUpSource(
    domain: LevelDomain.quest,
    subjectUid: 'q-01',
    level: 2,
    date: today,
  ),
  LevelUpSource(
    domain: LevelDomain.finance,
    subjectUid: '',
    level: 3,
    date: today.addDays(-1),
  ),
  QuestCompletionSource(questUid: 'q-09', date: today),
];

void main() {
  group('deriveLedger', () {
    test('counts the same event once, even from two devices', () {
      final entries = deriveLedger([habit('h'), habit('h')], today: today);
      expect(entries, hasLength(1));
      expect(entries.single.id, 'habit_complete:h:2026-09-25');
      expect(entries.single.amount, 10);
    });

    test('ignores future-dated records and stale habit backfills', () {
      final entries = deriveLedger([
        habit('future', date: today.addDays(2)),
        habit('tomorrow', date: today.addDays(1)), // timezone slack
        habit('late', date: today.addDays(-3), recordedOn: today),
        habit('grace', date: today.addDays(-2), recordedOn: today),
      ], today: today);
      expect(entries.map((e) => e.id), [
        'habit_complete:grace:2026-09-23',
        'habit_complete:tomorrow:2026-09-26',
      ]);
    });

    test('applies per-day count limits deterministically', () {
      final food = [
        for (var i = 0; i < 8; i++) FoodLogSource(entryUid: 'f$i', date: today),
      ];
      final entries = deriveLedger(food, today: today);
      expect(entries, hasLength(XpPolicy.v1.foodLogsPerDay));
      expect(entries.map((e) => e.id), [
        for (var i = 0; i < 6; i++) 'food:f$i',
      ]);
    });

    test('non-qualifying activity earns nothing and uses no daily slot', () {
      final entries = deriveLedger([
        ActivityLogSource(
          activityUid: 'short',
          minutes: 9,
          activityLevel: 3,
          date: today,
        ),
        ActivityLogSource(
          activityUid: 'long',
          minutes: 45,
          activityLevel: 3,
          date: today,
        ),
      ], today: today);
      expect(entries.single.id, 'activity:long');
      expect(entries.single.amount, 30);
    });

    test('caps everyday XP per category but never level-ups', () {
      final sources = [
        for (var i = 0; i < 8; i++) habit('h$i', level: 4), // 8 × 40 = 320
        LevelUpSource(
          domain: LevelDomain.habit,
          subjectUid: 'h0',
          level: 4,
          date: today,
        ),
      ];
      final totals = ledgerTotals(deriveLedger(sources, today: today));
      expect(totals.byCategory[XpCategory.habits], 300 + 200);
    });

    test('is independent of input order', () {
      final sources = fixtureSources();
      final shuffled = [...sources]..shuffle(Random(3));
      expect(
        deriveLedger(shuffled, today: today),
        deriveLedger(sources, today: today),
      );
    });

    test('matches the golden ledger (server contract)', () {
      final derived = deriveLedger(fixtureSources(), today: today);
      final file = File('test/goldens/ledger_v1.json');
      final json = const JsonEncoder.withIndent(
        '  ',
      ).convert(derived.map((e) => e.toJson()).toList());
      if (Platform.environment['UPDATE_GOLDENS'] == 'true') {
        file
          ..createSync(recursive: true)
          ..writeAsStringSync('$json\n');
      }
      final golden = (jsonDecode(file.readAsStringSync()) as List)
          .cast<Map<String, Object?>>()
          .map(LedgerEntry.fromJson)
          .toList();
      expect(derived, golden);
    }, testOn: 'vm'); // Reads the golden file with dart:io.
  });

  group('diffLedger', () {
    final a = LedgerEntry(
      id: 'food:a',
      source: 'food_entries/a',
      category: XpCategory.health,
      amount: 5,
      date: today,
      policyVersion: 1,
    );
    final b = LedgerEntry(
      id: 'food:b',
      source: 'food_entries/b',
      category: XpCategory.health,
      amount: 5,
      date: today,
      policyVersion: 1,
    );

    test('removes entries whose source is gone (revoked XP)', () {
      final diff = diffLedger(existing: [a, b], derived: [a]);
      expect(diff.upserts, isEmpty);
      expect(diff.removals, ['food:b']);
    });

    test('upserts new and changed awards, ignoring authority', () {
      final changed = LedgerEntry(
        id: a.id,
        source: a.source,
        category: a.category,
        amount: 0 + 7,
        date: a.date,
        policyVersion: 1,
      );
      final diff = diffLedger(
        existing: [a.withAuthority(XpAuthority.server)],
        derived: [changed, b],
      );
      expect(diff.upserts, [changed, b]);
      expect(diff.removals, isEmpty);
      expect(
        diffLedger(
          existing: [a.withAuthority(XpAuthority.server)],
          derived: [a],
        ).isEmpty,
        isTrue,
      );
    });
  });

  group('LevelCurve', () {
    test('matches the original thresholds', () {
      expect(LevelCurve.resolve(0).level, 1);
      expect(LevelCurve.resolve(99).level, 1);
      expect(LevelCurve.resolve(100).level, 2);
      expect(LevelCurve.resolve(299).level, 2);
      expect(LevelCurve.resolve(300).level, 3);
      expect(LevelCurve.resolve(-50), LevelProgress.zero);
    });

    test('tracks progress within a level', () {
      final p = LevelCurve.resolve(150);
      expect(p.xpIntoLevel, 50);
      expect(p.xpForNextLevel, 200);
      expect(p.fraction, closeTo(0.25, 1e-9));
    });

    test('is consistent for large totals', () {
      for (final xp in [4950, 4999, 5000, 123456, 9999999]) {
        final p = LevelCurve.resolve(xp);
        expect(LevelCurve.cumulativeXpForLevel(p.level), lessThanOrEqualTo(xp));
        expect(LevelCurve.cumulativeXpForLevel(p.level + 1), greaterThan(xp));
      }
    });
  });
}
