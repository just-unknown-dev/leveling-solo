import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/game/game_scene.dart';
import 'package:leveling_solo/core/game/haptics_service.dart';
import 'package:leveling_solo/core/game/sfx_service.dart';
import 'package:leveling_solo/features/boss/scene/boss_battle_scene.dart';
import 'package:leveling_solo/features/pip/art/pip_image_cache.dart';

class _Sfx implements SfxService {
  final List<Sfx> played = [];

  @override
  Future<void> play(Sfx sfx) async => played.add(sfx);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Haptics implements HapticsService {
  int lightCount = 0;

  @override
  void light() => lightCount++;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(jge.Engine.resetInstance);

  const colors = BossBattleColors(
    background: Color(0xFF131920),
    ground: Color(0xFF26313B),
    damage: Color(0xFFE2B869),
    spark: Color(0xFFE2C46E),
  );

  List<BossHit> hits(List<int> damages) => [
    for (final (i, damage) in damages.indexed)
      BossHit(id: 'food:$i', date: LocalDate(2026, 9, 25), damage: damage),
  ];

  Future<(jge.Engine, SceneContext, _Sfx, _Haptics)> start({
    bool reduceMotion = false,
  }) async {
    final engine = jge.Engine();
    expect(await engine.initialize(), isTrue);
    engine.start();
    final sfx = _Sfx();
    final haptics = _Haptics();
    return (
      engine,
      SceneContext(
        engine: engine,
        viewport: const Size(320, 232),
        pipImages: PipImageCache(),
        sfx: sfx,
        haptics: haptics,
        reduceMotion: reduceMotion,
      ),
      sfx,
      haptics,
    );
  }

  /// Steps the engine and the scene like the game host does.
  void run(jge.Engine engine, BossBattleScene scene, double seconds) {
    for (var i = 0; i < (seconds * 60).round(); i++) {
      engine.systemManager.runUpdateCycle(1 / 60);
      scene.update(1 / 60);
    }
  }

  test('enters, replays each hit, then exits cleanly', () async {
    final (engine, ctx, sfx, haptics) = await start();
    final shownHp = <int>[];
    final started = <int>[];
    var done = 0;
    final scene = BossBattleScene(
      boss: BossId.snoozeSlime,
      pip: const PipSpriteKey(level: 3, expression: PipExpression.cheer),
      colors: colors,
      damageText: (damage) => '−$damage',
      onReplayStart: started.add,
      onHit: shownHp.add,
      onDone: () => done++,
    )..replay(hits([10, 4, 8]), hpBefore: 60);

    final baseline = engine.rendering.renderableCount;
    await scene.enter(ctx);
    expect(engine.rendering.renderableCount, baseline + 3);
    expect(scene.replaying, isTrue);
    expect(started, [60]);

    run(engine, scene, BossBattleScene.startDelay + 0.3);
    expect(shownHp, [50], reason: 'the first strike landed');
    expect(scene.pendingStrikes, hasLength(3), reason: 'still on strike 1');
    expect(scene.liveEffects, greaterThan(0), reason: 'sparks and a number');
    expect(engine.rendering.camera.trauma, greaterThan(0), reason: 'shake');

    run(engine, scene, 3);
    expect(shownHp, [50, 46, 38]);
    expect(scene.shownHp, 38);
    expect(done, 1);
    expect(scene.replaying, isFalse);
    expect(sfx.played, [Sfx.bossHit, Sfx.bossHit, Sfx.bossHit]);
    expect(haptics.lightCount, 3);
    expect(scene.liveEffects, 0, reason: 'numbers and sparks cleaned up');

    scene.exit();
    expect(engine.rendering.renderableCount, baseline);
    engine.stop();
  });

  test(
    'a big backlog replays as ten strikes and can defeat the boss',
    () async {
      final (engine, ctx, sfx, _) = await start();
      final shownHp = <int>[];
      var done = 0;
      final scene = BossBattleScene(
        boss: BossId.impulseImp,
        pip: const PipSpriteKey(level: 12),
        colors: colors,
        damageText: (damage) => '−$damage',
        onHit: shownHp.add,
        onDone: () => done++,
      )..replay(hits(List.filled(14, 5)), hpBefore: 70);

      await scene.enter(ctx);
      expect(scene.pendingStrikes, hasLength(10));
      run(engine, scene, 12);
      expect(shownHp, hasLength(10));
      expect(shownHp.last, 0);
      expect(done, 1);
      expect(sfx.played, hasLength(10));

      scene.exit();
      engine.stop();
    },
  );

  test('reduced motion never shakes and still finishes', () async {
    final (engine, ctx, _, _) = await start(reduceMotion: true);
    var done = 0;
    final scene = BossBattleScene(
      boss: BossId.doomscrollWisp,
      pip: const PipSpriteKey(level: 1),
      colors: colors,
      damageText: (damage) => '−$damage',
      onDone: () => done++,
    )..replay(hits([10, 10]), hpBefore: 100);

    await scene.enter(ctx);
    for (var i = 0; i < 180; i++) {
      engine.systemManager.runUpdateCycle(1 / 60);
      scene.update(1 / 60);
      expect(engine.rendering.camera.trauma, 0);
    }
    expect(done, 1);
    scene.exit();
    engine.stop();
  });

  test('can be entered again and continues the replay', () async {
    final (engine, ctx, _, _) = await start();
    final shownHp = <int>[];
    final scene = BossBattleScene(
      boss: BossId.clutterGolem,
      pip: const PipSpriteKey(level: 5),
      colors: colors,
      damageText: (damage) => '−$damage',
      onHit: shownHp.add,
    )..replay(hits([10, 10, 10]), hpBefore: 100);

    final baseline = engine.rendering.renderableCount;
    await scene.enter(ctx);
    run(engine, scene, BossBattleScene.startDelay + 0.3);
    expect(shownHp, [90]);
    scene.exit();
    expect(engine.rendering.renderableCount, baseline);

    await scene.enter(ctx);
    expect(engine.rendering.renderableCount, baseline + 3);
    scene.onResize(const Size(400, 260));
    run(engine, scene, 4);
    expect(shownHp, [90, 80, 70]);
    scene.exit();
    engine.stop();
  });

  test('with nothing to replay the scene just idles', () async {
    final (engine, ctx, sfx, _) = await start();
    var done = 0;
    final scene = BossBattleScene(
      boss: BossId.snoozeSlime,
      pip: const PipSpriteKey(level: 1),
      colors: colors,
      damageText: (damage) => '−$damage',
      onDone: () => done++,
    )..replay(const [], hpBefore: 100);
    await scene.enter(ctx);
    run(engine, scene, 2);
    expect(done, 0);
    expect(sfx.played, isEmpty);
    scene.exit();
    engine.stop();
  });
}
