import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/game/game_scene.dart';
import 'package:leveling_solo/core/game/haptics_service.dart';
import 'package:leveling_solo/core/game/sfx_service.dart';
import 'package:leveling_solo/features/games/firefly/firefly_game.dart';
import 'package:leveling_solo/features/games/firefly/firefly_painter.dart';
import 'package:leveling_solo/features/games/firefly/firefly_scene.dart';
import 'package:leveling_solo/features/games/firefly/firefly_sim.dart';
import 'package:leveling_solo/features/pip/art/pip_image_cache.dart';

class _Sfx implements SfxService {
  final List<Sfx> played = [];

  @override
  Future<void> play(Sfx sfx) async => played.add(sfx);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Haptics implements HapticsService {
  final List<String> felt = [];

  @override
  void selection() => felt.add('selection');

  @override
  void light() => felt.add('light');

  @override
  void medium() => felt.add('medium');

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

ScenePointer _pointer(ScenePointerPhase phase, Offset local) =>
    ScenePointer(phase: phase, pointer: 1, local: local, world: Offset.zero);

/// Drops [kind] over the catch area.
FallingThing _dropOnPip(FireflyGame game, FireflyKind kind) {
  final sim = game.sim;
  return sim.drop(
    kind,
    x: (sim.catchLeft + sim.catchRight) / 2,
    y: sim.config.fallDistance - 12,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(jge.Engine.resetInstance);

  const viewport = Size(360, 640);
  const pip = PipSpriteKey(level: 12, expression: PipExpression.happy);

  Future<(jge.Engine, SceneContext)> start({bool reduceMotion = false}) async {
    final engine = jge.Engine();
    expect(await engine.initialize(), isTrue);
    engine.start();
    return (
      engine,
      SceneContext(
        engine: engine,
        viewport: viewport,
        pipImages: PipImageCache(),
        sfx: _Sfx(),
        haptics: _Haptics(),
        reduceMotion: reduceMotion,
      ),
    );
  }

  /// Renders one frame into a throwaway canvas (runs every render callback).
  void render(jge.Engine engine, Size size) {
    final recorder = ui.PictureRecorder();
    engine.rendering.render(Canvas(recorder), size);
    recorder.endRecording().dispose();
  }

  void frame(jge.Engine engine, FireflyGame game, FireflyScene scene) {
    game.advance(1 / 60);
    scene.update(1 / 60);
    engine.systemManager.runUpdateCycle(1 / 60);
  }

  group('Firefly Catch scene', () {
    test('enters, runs, sparkles, yawns and exits cleanly', () async {
      final (engine, ctx) = await start();
      final game = FireflyGame(seed: 3);
      final scene = FireflyScene(game: game, pip: pip, topInset: 24);
      final before = engine.rendering.renderableCount;

      await scene.enter(ctx);
      expect(scene.isBuilt, isTrue);
      expect(scene.renderableCount, 3);
      expect(engine.rendering.renderableCount, before + 3);
      expect(scene.face, PipExpression.happy);
      render(engine, viewport);

      // A drag to the left starts the run and glides Pip there.
      final x = game.sim.pipX;
      scene
        ..onPointer(_pointer(ScenePointerPhase.down, const Offset(200, 400)))
        ..onPointer(_pointer(ScenePointerPhase.move, const Offset(40, 400)));
      for (var i = 0; i < 60 * 2; i++) {
        frame(engine, game, scene);
      }
      scene.onPointer(_pointer(ScenePointerPhase.up, const Offset(40, 400)));
      expect(game.sim.started, isTrue);
      expect(game.sim.pipX, lessThan(x - 30));

      // A catch sparkles with particles.
      _dropOnPip(game, FireflyKind.firefly);
      for (var i = 0; i < 60 && game.sim.caught == 0; i++) {
        frame(engine, game, scene);
      }
      expect(game.sim.caught, 1);
      expect(
        engine.rendering.renderables.whereType<jge.ParticleEmitter>(),
        isNotEmpty,
        reason: 'a sparkle burst is playing',
      );
      render(engine, viewport);

      // A sleepy puff: Pip's face turns sleepy.
      _dropOnPip(game, FireflyKind.puff);
      for (var i = 0; i < 120 && !game.sim.yawning; i++) {
        frame(engine, game, scene);
      }
      expect(game.sim.yawning, isTrue);
      expect(scene.face, PipExpression.sleepy);

      for (var i = 0; i < 60 * 6; i++) {
        frame(engine, game, scene);
        if (i % 30 == 0) render(engine, viewport);
      }

      scene.onResize(const Size(800, 400));
      expect(scene.view.size, const Size(800, 400));
      render(engine, const Size(800, 400));

      scene.exit();
      expect(scene.isBuilt, isFalse);
      expect(game.eventListeners, isEmpty);
      final left = engine.rendering.renderables
          .where((r) => r is! jge.ParticleEmitter)
          .length;
      expect(left, before);

      // It can be entered again.
      await scene.enter(ctx);
      expect(scene.renderableCount, 3);
      scene.exit();
      engine.stop();
      game.dispose();
    });

    test('plays a whole run to the finale', () async {
      final (engine, ctx) = await start();
      final game = FireflyGame(seed: 8)..start();
      final scene = FireflyScene(game: game, pip: pip);
      await scene.enter(ctx);
      for (var i = 0; i < 60 * 62 && !game.sim.isOver; i++) {
        final next = game.sim.things
            .where((t) => t.state == FallingState.falling)
            .fold<FallingThing?>(
              null,
              (best, t) => best == null || t.y > best.y ? t : best,
            );
        if (next != null) game.sim.setTarget(next.x);
        frame(engine, game, scene);
        if (i % 120 == 0 || game.sim.phase == FireflyPhase.finale) {
          render(engine, viewport);
        }
      }
      expect(game.sim.isOver, isTrue);
      expect(game.sim.score, greaterThan(0));
      expect(scene.face, PipExpression.cheer);
      scene.exit();
      engine.stop();
      game.dispose();
    });

    test('draws with reduced motion (no particles)', () async {
      final (engine, ctx) = await start(reduceMotion: true);
      final game = FireflyGame(seed: 1)..start();
      final scene = FireflyScene(game: game, pip: pip);
      await scene.enter(ctx);
      _dropOnPip(game, FireflyKind.golden);
      for (var i = 0; i < 60 * 3; i++) {
        frame(engine, game, scene);
      }
      render(engine, viewport);
      expect(game.sim.goldenCaught, 1);
      expect(
        engine.rendering.renderables.whereType<jge.ParticleEmitter>(),
        isEmpty,
      );
      scene.exit();
      engine.stop();
      game.dispose();
    });
  });

  group('Firefly Catch game', () {
    test('sounds and haptics for fireflies, golden motes and puffs', () {
      final sfx = _Sfx();
      final haptics = _Haptics();
      final game = FireflyGame(
        seed: 2,
        sfx: sfx,
        haptics: haptics,
        config: const FireflyConfig(firstSpawn: 1000),
      )..start();
      var hudChanges = 0;
      game.addListener(() => hudChanges++);

      void catchIt(FireflyKind kind) {
        _dropOnPip(game, kind);
        for (var i = 0; i < 120 && game.sim.things.isNotEmpty; i++) {
          game.advance(1 / 60);
        }
        expect(game.sim.things, isEmpty, reason: 'caught');
      }

      catchIt(FireflyKind.firefly);
      expect(sfx.played, [Sfx.mote]);
      expect(haptics.felt, ['light']);
      expect(game.effects.single.points, 1);
      expect(game.caughtAny, isTrue);

      catchIt(FireflyKind.golden);
      expect(sfx.played.last, Sfx.purchase);
      expect(haptics.felt.last, 'medium');

      catchIt(FireflyKind.puff);
      expect(sfx.played.last, Sfx.tap);
      expect(haptics.felt, hasLength(2), reason: 'no haptic for a puff');
      expect(game.expression, PipExpression.sleepy);
      expect(hudChanges, greaterThan(0));

      // Paused: nothing moves.
      game.paused = true;
      final clock = game.sim.clock;
      game.advance(1);
      expect(game.sim.clock, clock);
      game.paused = false;

      game.restart(seed: 5);
      expect(game.sim.phase, FireflyPhase.ready);
      expect(game.sim.score, 0);
      expect(game.effects, isEmpty);
      game.dispose();
    });

    test('taps step, holds and drags glide', () {
      final game = FireflyGame(
        seed: 4,
        config: const FireflyConfig(firstSpawn: 1000),
      );
      final x = game.sim.pipX;
      // A quick tap on the right half.
      game
        ..pointerDown(1, 20, rightHalf: true)
        ..pointerUp(1);
      expect(game.sim.started, isTrue);
      for (var i = 0; i < 60; i++) {
        game.advance(1 / 60);
      }
      expect(game.sim.pipX, closeTo(x + game.config.nudgeDistance, 0.5));

      // A finger held still glides Pip under it.
      game.pointerDown(2, 30, rightHalf: false);
      for (var i = 0; i < 120; i++) {
        game.advance(1 / 60);
      }
      expect(game.sim.pipX, closeTo(30, 1));
      // ...and follows it when it moves.
      game.pointerMove(2, 150);
      for (var i = 0; i < 120; i++) {
        game.advance(1 / 60);
      }
      expect(game.sim.pipX, closeTo(150, 1));
      game.pointerUp(2);
      expect(game.sim.pipX, closeTo(150, 1), reason: 'no step after a hold');

      // Arrow keys.
      game.keyDirection(-1);
      for (var i = 0; i < 30; i++) {
        game.advance(1 / 60);
      }
      expect(game.sim.pipVx, lessThan(-game.config.pipMaxSpeed * 0.9));
      game.keyDirection(0);
      expect(game.sim.direction, 0);
      game.dispose();
    });

    test('the expression follows the streak and the glow', () {
      final game = FireflyGame(
        seed: 9,
        config: const FireflyConfig(firstSpawn: 1000),
      )..start();
      expect(game.expression, PipExpression.happy);
      for (var i = 0; i < 3; i++) {
        _dropOnPip(game, FireflyKind.firefly);
        for (var j = 0; j < 90; j++) {
          game.advance(1 / 60);
        }
      }
      expect(game.sim.streak, 3);
      expect(game.expression, PipExpression.cheer);
      game.dispose();
    });
  });

  group('Firefly Catch view', () {
    test('keeps the art crisp and Pip and the jar on the grass', () {
      final view = FireflyView(viewport, devicePixelRatio: 3, topInset: 24);
      final c = view.config;
      expect((view.pixel * 3) % 1, closeTo(0, 1e-9));
      expect((view.pipPixel * 3) % 1, closeTo(0, 1e-9));
      expect(view.pipSize, view.pipPixel * 16);
      final rect = view.pipRect(100);
      expect(rect.bottom, view.groundY);
      expect(view.screenY(c.fallDistance), view.catchY);
      expect(view.screenY(0), view.spawnY);
      expect(view.spawnY, greaterThanOrEqualTo(24 + 100));
      expect(view.catchY, lessThan(view.groundY));
      // The jar's glass starts at its mouth, right of Pip.
      final jar = view.jarOrigin(100);
      expect(jar.dy + 2 * view.pixel, view.catchY);
      expect(jar.dx, greaterThan(rect.center.dx));
      // Pointers map back to the field.
      expect(view.worldX(view.screenX(123)), closeTo(123, 1e-9));
      expect(view.screenX(0), greaterThanOrEqualTo(0));
      expect(view.screenX(c.width), lessThanOrEqualTo(viewport.width + 0.5));

      // Wide windows keep the field centred and in proportion.
      final wide = FireflyView(const Size(1400, 800));
      expect(wide.fieldLeft, greaterThan(200));
      expect(wide.unit, closeTo(800 / 340, 1e-9));
    });

    test('the jar fills with the score', () {
      expect(FireflyPainter.jarFillRows(0), 0);
      expect(FireflyPainter.jarFillRows(1), 1);
      expect(FireflyPainter.jarFillRows(23), 7);
      expect(FireflyPainter.jarFillRows(45), 13);
      expect(FireflyPainter.jarFillRows(200), 13);
    });
  });
}
