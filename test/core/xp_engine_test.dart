import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/leveling/xp_engine.dart';

import '../support/harness.dart';

/// Serves whatever sources the test puts in [sources].
class FakeProvider implements XpSourceProvider {
  final List<XpSource> sources = [];

  @override
  Future<List<XpSource>> xpSourcesOn(LocalDate date) async =>
      sources.where((s) => s.date == date).toList();
}

void main() {
  final today = LocalDate(2026, 9, 25);
  late XpEngine xp;
  late FakeProvider provider;

  setUp(() async {
    final db = await memoryDatabase();
    provider = FakeProvider();
    xp = XpEngine(
      database: db,
      clock: FixedClock(DateTime(2026, 9, 25, 12)),
      ownerUid: () => 'u',
    )..registerProviders([provider]);
    await xp.ensureSchema();
    await xp.load();
  });

  FoodLogSource food(String uid) => FoodLogSource(entryUid: uid, date: today);

  test('awards XP for new sources and revokes it when they go away', () async {
    provider.sources.addAll([food('a'), food('b')]);
    await xp.reconcileDay(today);
    expect(xp.totalXp.value, 10);
    expect(xp.categoryXp.value['health'], 10);

    provider.sources.removeWhere(
      (s) => s is FoodLogSource && s.entryUid == 'a',
    );
    await xp.reconcileDay(today);
    expect(xp.totalXp.value, 5);
  });

  test('reconciling again changes nothing (idempotent)', () async {
    provider.sources.add(food('a'));
    await xp.reconcileDay(today);
    await xp.reconcileDay(today);
    expect(xp.totalXp.value, 5);
    expect(await xp.collectPending(), hasLength(1));
  });

  test('the ledger survives a reload', () async {
    provider.sources.add(
      LevelUpSource(
        domain: LevelDomain.quest,
        subjectUid: 'q',
        level: 3,
        date: today,
      ),
    );
    await xp.reconcileDay(today);
    await xp.load();
    expect(xp.totalXp.value, 150);
    expect(xp.progress.value.level, 2);
  });

  test('pulses leveledUp when the player level rises', () async {
    provider.sources.add(
      LevelUpSource(
        domain: LevelDomain.finance,
        subjectUid: '',
        level: 2,
        date: today,
      ),
    );
    await xp.reconcileDay(today);
    expect(xp.leveledUp.value, isTrue);
    xp.acknowledgeLevelUp();
    expect(xp.leveledUp.value, isFalse);
  });

  group('server authority (next build)', () {
    test('the client derives XP as pending and writes nothing', () async {
      xp.setAuthority(XpAuthority.server);
      provider.sources.add(food('a'));
      await xp.reconcileDay(today);

      expect(xp.totalXp.value, 5);
      expect(xp.pendingXp.value, 5);
      expect(await xp.collectPending(), isEmpty);
    });

    test('server entries replace the pending ones', () async {
      xp.setAuthority(XpAuthority.server);
      provider.sources.add(food('a'));
      await xp.reconcileDay(today);

      final serverEntries = deriveLedger(provider.sources, today: today);
      await xp.acceptServerEntries(serverEntries);

      expect(xp.pendingXp.value, 0);
      expect(xp.totalXp.value, 5);
      await xp.load();
      expect(xp.totalXp.value, 5, reason: 'server entries are stored');
    });
  });
}
