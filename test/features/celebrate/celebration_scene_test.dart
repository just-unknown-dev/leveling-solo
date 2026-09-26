import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/game/game_host.dart';
import 'package:leveling_solo/features/celebrate/scene/celebration_scene.dart';
import 'package:leveling_solo/features/pip/art/pip_image_cache.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(jge.Engine.resetInstance);

  const phone = Size(390, 844);

  /// Steps the engine [seconds] at 60 fps, recording beat changes.
  List<CelebrationBeat> run(
    GameHost host,
    CelebrationScene scene,
    double seconds,
  ) {
    final beats = <CelebrationBeat>[scene.beat.value];
    void record() => beats.add(scene.beat.value);
    scene.beat.addListener(record);
    for (var i = 0; i < (seconds * 60).round(); i++) {
      host.engine.systemManager.runUpdateCycle(1 / 60);
    }
    scene.beat.removeListener(record);
    return beats;
  }

  test('the rank-up cutscene runs to completion', () async {
    final pips = PipImageCache();
    final host = GameHost(pipImages: pips);
    final scene = CelebrationScene.rankUp(fromLevel: 19, toLevel: 20);
    final lease = await host.enter(scene, viewport: phone);
    expect(lease, isNotNull);
    expect(scene.transparent, isTrue);
    expect(scene.defersCelebrations, isFalse);
    expect(scene.pip, isNotNull);
    final before = pips.cached(
      const PipSpriteKey(level: 19, expression: PipExpression.neutral),
    );
    expect(scene.pip!.image, same(before));

    final beats = run(host, scene, 3.3);
    expect(beats, [
      CelebrationBeat.gather,
      CelebrationBeat.transform,
      CelebrationBeat.reveal,
      CelebrationBeat.card,
      CelebrationBeat.done,
    ]);
    expect(scene.isComplete, isTrue);
    // Pip took its new form, then handed over to the rank card.
    final after = pips.cached(
      const PipSpriteKey(level: 20, expression: PipExpression.cheer),
    );
    expect(scene.pip!.image, same(after));
    expect(scene.pip!.opacity, lessThan(0.01));

    // Confetti settles and the engine is left clean on exit.
    run(host, scene, 4);
    host.exit(lease!);
    expect(host.engine.rendering.renderableCount, 0);
    expect(host.engine.animation.animationCount, 0);
  });

  test('the level-up sparkle runs to completion', () async {
    final pips = PipImageCache();
    final host = GameHost(pipImages: pips);
    final scene = CelebrationScene.levelUp(
      fromLevel: 12,
      toLevel: 13,
      anchor: const Offset(64, 64),
    );
    await host.enter(scene, viewport: const Size(240, 240));
    // Pip stands on the anchor (the world origin is the surface centre).
    expect(scene.pip!.position.x, -56);
    expect(scene.pip!.position.y, -56);

    final beats = run(host, scene, 1.5);
    expect(beats, [
      CelebrationBeat.gather,
      CelebrationBeat.transform,
      CelebrationBeat.reveal,
      CelebrationBeat.done,
    ]);
    final after = pips.cached(
      const PipSpriteKey(level: 13, expression: PipExpression.happy),
    );
    expect(scene.pip!.image, same(after));
    expect(scene.pip!.scaleX, closeTo(1, 0.02));
    expect(scene.pip!.scaleY, closeTo(1, 0.02));
    expect(scene.pip!.scale.x, closeTo(1, 0.001));
  });

  test('the flash and shake play only without reduced motion', () async {
    Future<(bool, double)> flashAt(bool reduceMotion) async {
      jge.Engine.resetInstance();
      final host = GameHost();
      final scene = CelebrationScene.rankUp(fromLevel: 4, toLevel: 5);
      await host.enter(scene, viewport: phone, reduceMotion: reduceMotion);
      run(host, scene, 1.6);
      final camera = host.engine.rendering.camera;
      return (camera.effectManager.hasEffects, camera.trauma);
    }

    final (flash, shake) = await flashAt(false);
    expect(flash, isTrue);
    expect(shake, greaterThan(0));

    final (calmFlash, calmShake) = await flashAt(true);
    expect(calmFlash, isFalse);
    expect(calmShake, 0);
  });

  test('skip jumps to the end and the scene can play again', () async {
    final host = GameHost();
    final scene = CelebrationScene.rankUp(fromLevel: 9, toLevel: 10);
    final lease = await host.enter(scene, viewport: phone);
    run(host, scene, 0.5);
    scene.skip();
    expect(scene.isComplete, isTrue);
    expect(scene.pip!.visible, isFalse);
    host.exit(lease!);

    await host.enter(scene, viewport: phone);
    expect(scene.beat.value, CelebrationBeat.gather);
    expect(scene.pip!.visible, isTrue);
    expect(run(host, scene, 3.3).last, CelebrationBeat.done);
  });
}
