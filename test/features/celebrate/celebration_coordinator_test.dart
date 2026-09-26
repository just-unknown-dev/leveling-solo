import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/core/game/game_host.dart';
import 'package:leveling_solo/core/game/game_scene.dart';
import 'package:leveling_solo/features/celebrate/state/celebration_coordinator.dart';

import '../../support/harness.dart';

/// Sets the player's total XP so they are exactly at [level].
Future<void> reachLevel(Harness h, int level) => h.xp.acceptServerEntries([
  LedgerEntry(
    id: 'test-xp',
    source: 'test/xp',
    category: XpCategory.habits,
    amount: LevelCurve.cumulativeXpForLevel(level),
    date: h.clock.today(),
    policyVersion: 1,
  ),
]);

/// Lets timers (debounce, adopt window) and stored writes run.
Future<void> settle([int ms = 5]) async {
  for (var i = 0; i < 4; i++) {
    await Future<void>.delayed(Duration(milliseconds: ms));
  }
}

class _Game extends GameScene {
  @override
  Future<void> enter(SceneContext ctx) async {}

  @override
  void update(double dt) {}

  @override
  void exit() {}
}

class _Sparkle extends _Game {
  @override
  bool get transparent => true;
}

void main() {
  late Harness h;
  final coordinators = <CelebrationCoordinator>[];

  setUp(() async => h = await Harness.create());
  tearDown(() {
    for (final c in coordinators) {
      c.dispose();
    }
    coordinators.clear();
  });

  CelebrationCoordinator start({
    GameHost? host,
    Duration adoptWindow = Duration.zero,
    Duration debounce = Duration.zero,
  }) {
    final c = CelebrationCoordinator(
      xp: h.xp,
      kv: h.kv,
      ownerUid: h.ownerUid,
      sync: h.sync,
      host: host,
      accountChanges: h.cloudUid,
      debounce: debounce,
      adoptWindow: adoptWindow,
    )..start();
    coordinators.add(c);
    return c;
  }

  Future<int?> storedBaseline([String owner = 'local-guest']) =>
      h.kv.readInt(StorageKeys.celebrateLevelSeen(owner));

  test('a missing baseline is set silently to the current level', () async {
    await reachLevel(h, 7);
    final c = start();
    await c.ready;
    await settle();
    expect(c.pending.value, isNull);
    expect(c.baseline, 7);
    expect(await storedBaseline(), 7);
  });

  test('several levels at once make one level-up moment', () async {
    final c = start(debounce: const Duration(milliseconds: 60));
    await c.ready;
    await reachLevel(h, 2);
    await reachLevel(h, 3);
    await reachLevel(h, 4);
    expect(c.pending.value, isNull);
    await settle(40);
    expect(c.pending.value, const LevelUpMoment(fromLevel: 1, toLevel: 4));
    expect(await storedBaseline(), 4);

    c.dismiss();
    expect(c.pending.value, isNull);
  });

  test('crossing a rank boundary makes a rank-up moment', () async {
    await reachLevel(h, 3);
    final c = start();
    await c.ready;
    await reachLevel(h, 5);
    await settle();
    final moment = c.pending.value;
    expect(moment, const RankUpMoment(fromLevel: 3, toLevel: 5));
    expect(moment!.fromRank, PlayerRank.e);
    expect(moment.toRank, PlayerRank.d);
    expect(moment.pipChange.evolved, isTrue);
  });

  test('level drops are ignored and regained levels not replayed', () async {
    await reachLevel(h, 4);
    final c = start();
    await c.ready;

    await reachLevel(h, 2);
    await settle();
    expect(c.pending.value, isNull);
    expect(c.baseline, 4);

    await reachLevel(h, 4);
    await settle();
    expect(c.pending.value, isNull);

    await reachLevel(h, 6);
    await settle();
    expect(c.pending.value, const RankUpMoment(fromLevel: 4, toLevel: 6));
  });

  test('a level missed while the app was closed is celebrated', () async {
    await h.kv.writeInt(StorageKeys.celebrateLevelSeen('local-guest'), 2);
    await reachLevel(h, 3);
    final c = start();
    await c.ready;
    await settle();
    expect(c.pending.value, const LevelUpMoment(fromLevel: 2, toLevel: 3));
  });

  test('moments wait while a game holds the engine, then merge', () async {
    final host = GameHost(enabled: false);
    final c = start(host: host);
    await c.ready;

    host.activeScene.value = _Game();
    expect(c.held.value, isTrue);
    await reachLevel(h, 3);
    await settle();
    await reachLevel(h, 6);
    await settle();
    expect(c.pending.value, isNull);
    expect(await storedBaseline(), 6);

    host.activeScene.value = null;
    expect(c.held.value, isFalse);
    expect(c.pending.value, const RankUpMoment(fromLevel: 1, toLevel: 6));
  });

  test('transparent scenes (celebrations) do not hold moments', () async {
    final host = GameHost(enabled: false);
    final c = start(host: host);
    await c.ready;
    host.activeScene.value = _Sparkle();
    await reachLevel(h, 2);
    await settle();
    expect(c.pending.value, const LevelUpMoment(fromLevel: 1, toLevel: 2));
  });

  test('moments wait during the welcome flow', () async {
    final c = start();
    await c.ready;
    c.location.value = Routes.welcome;
    await reachLevel(h, 2);
    await settle();
    expect(c.pending.value, isNull);
    c.location.value = Routes.today;
    expect(c.pending.value, const LevelUpMoment(fromLevel: 1, toLevel: 2));
  });

  test('a moment that arrives while one shows comes next', () async {
    final c = start();
    await c.ready;
    await reachLevel(h, 2);
    await settle();
    await reachLevel(h, 3);
    await settle();
    expect(c.pending.value, const LevelUpMoment(fromLevel: 1, toLevel: 2));
    c.dismiss();
    expect(c.pending.value, const LevelUpMoment(fromLevel: 2, toLevel: 3));
    c.dismiss();
    expect(c.pending.value, isNull);
  });

  test('another account gets its own silent baseline', () async {
    await reachLevel(h, 3);
    final c = start();
    await c.ready;
    expect(await storedBaseline(), 3);

    h.cloudUid.value = 'user-2';
    await h.settle();
    await c.ready;
    await settle();
    expect(c.baseline, 3);
    expect(await storedBaseline('user-2'), 3);
    expect(c.pending.value, isNull);

    await reachLevel(h, 4);
    await settle();
    expect(c.pending.value, const LevelUpMoment(fromLevel: 3, toLevel: 4));
    expect(await storedBaseline('user-2'), 4);
    expect(await storedBaseline(), 3);
  });

  test('levels arriving just after adopting a baseline are absorbed', () async {
    final c = start(adoptWindow: const Duration(milliseconds: 80));
    await c.ready;
    // A late sync download right after first launch.
    await reachLevel(h, 12);
    await settle(2);
    expect(c.pending.value, isNull);
    expect(c.baseline, 12);

    await Future<void>.delayed(const Duration(milliseconds: 120));
    await reachLevel(h, 13);
    await settle();
    expect(c.pending.value, const LevelUpMoment(fromLevel: 12, toLevel: 13));
  });

  test('moments merge the level range and pick the kind', () {
    expect(
      CelebrationMoment.between(3, 4),
      const LevelUpMoment(fromLevel: 3, toLevel: 4),
    );
    expect(
      CelebrationMoment.between(4, 5),
      const RankUpMoment(fromLevel: 4, toLevel: 5),
    );
    expect(
      const LevelUpMoment(fromLevel: 1, toLevel: 2).extendedTo(9),
      const RankUpMoment(fromLevel: 1, toLevel: 9),
    );
  });
}
