import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/game/game_scene.dart';
import 'package:leveling_solo/core/game/haptics_service.dart';
import 'package:leveling_solo/core/game/pip_renderable.dart';
import 'package:leveling_solo/core/game/sfx_service.dart';
import 'package:leveling_solo/features/games/breathe/breathe_scene.dart';
import 'package:leveling_solo/features/games/breathe/breathe_session.dart';
import 'package:leveling_solo/features/games/breathe/breathe_sim.dart';
import 'package:leveling_solo/features/games/hop/hop_painter.dart';
import 'package:leveling_solo/features/games/hop/pip_hop_game.dart';
import 'package:leveling_solo/features/games/hop/pip_hop_scene.dart';
import 'package:leveling_solo/features/games/hop/pip_hop_sim.dart';
import 'package:leveling_solo/features/pip/art/pip_image_cache.dart';

class _Sfx implements SfxService {
  final List<Sfx> played = [];

  @override
  Future<void> play(Sfx sfx) async => played.add(sfx);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Haptics implements HapticsService {
  int count = 0;

  @override
  void selection() => count++;

  @override
  void medium() => count++;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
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

  group('Pip Hop scene', () {
    test('enters, draws the run, splashes, and exits cleanly', () async {
      final (engine, ctx) = await start();
      final game = PipHopGame(seed: 3);
      final scene = PipHopScene(game: game, pip: pip);
      final before = engine.rendering.renderableCount;

      await scene.enter(ctx);
      expect(scene.isBuilt, isTrue);
      expect(scene.renderableCount, 3);
      expect(engine.rendering.renderableCount, before + 3);

      // Pointers hop; the game runs from the screen's ticker (here: us).
      scene.onPointer(
        const ScenePointer(
          phase: ScenePointerPhase.down,
          pointer: 1,
          local: Offset(100, 300),
          world: Offset.zero,
        ),
      );
      scene.onPointer(
        const ScenePointer(
          phase: ScenePointerPhase.up,
          pointer: 1,
          local: Offset(100, 300),
          world: Offset.zero,
        ),
      );
      for (var i = 0; i < 60 * 8 && !game.sim.isOver; i++) {
        game.advance(1 / 60);
        scene.update(1 / 60);
        engine.systemManager.runUpdateCycle(1 / 60);
        if (i % 20 == 0) render(engine, viewport);
      }
      expect(game.sim.started, isTrue);
      expect(game.sim.hearts, lessThan(3), reason: 'walked off and splashed');
      expect(
        engine.rendering.renderables.whereType<jge.ParticleEmitter>(),
        isNotEmpty,
        reason: 'a splash burst is playing',
      );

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

    test('draws with reduced motion (no particles)', () async {
      final (engine, ctx) = await start(reduceMotion: true);
      final game = PipHopGame(seed: 1)..press();
      final scene = PipHopScene(game: game, pip: pip);
      await scene.enter(ctx);
      game.release();
      for (var i = 0; i < 60 * 6; i++) {
        game.advance(1 / 60);
        scene.update(1 / 60);
        engine.systemManager.runUpdateCycle(1 / 60);
      }
      render(engine, viewport);
      expect(
        engine.rendering.renderables.whereType<jge.ParticleEmitter>(),
        isEmpty,
      );
      scene.exit();
      engine.stop();
      game.dispose();
    });
  });

  group('Pip Hop game', () {
    test('plays sounds and haptics for hops, motes and splashes', () {
      final sfx = _Sfx();
      final haptics = _Haptics();
      final game = PipHopGame(seed: 2, sfx: sfx, haptics: haptics);
      var hudChanges = 0;
      game.addListener(() => hudChanges++);
      game
        ..press()
        ..advance(1 / 60)
        ..release();
      for (var i = 0; i < 60 * 5; i++) {
        game.advance(1 / 60);
      }
      expect(sfx.played, contains(Sfx.hop));
      expect(sfx.played, contains(Sfx.splash));
      expect(haptics.count, greaterThan(0));
      expect(hudChanges, greaterThan(0));
      expect(game.effects.any((fx) => fx.type == HopEventType.splash), isTrue);

      // Paused: nothing moves.
      game.paused = true;
      final clock = game.sim.clock;
      game.advance(1);
      expect(game.sim.clock, clock);
      game.paused = false;

      game.restart(seed: 5);
      expect(game.sim.phase, HopPhase.ready);
      expect(game.sim.hearts, 3);
      expect(game.effects, isEmpty);
      game.dispose();
    });

    test('the view keeps Pip on its column and the pads on the water', () {
      final view = HopView(viewport, devicePixelRatio: 3);
      final game = PipHopGame(seed: 1);
      final rect = view.pipRect(game.sim, game.cameraX);
      expect(rect.center.dx, closeTo(view.pipColumn, 0.01));
      expect(rect.bottom, closeTo(view.waterY, 0.01));
      expect((view.pipSize / 16 * 3) % 1, closeTo(0, 1e-9));
      // Whole device pixels per world unit.
      expect((view.scale * 3) % 1, closeTo(0, 1e-9));
      game.dispose();
    });
  });

  group('Breathe scene', () {
    test('Pip grows with the breath; enters and exits cleanly', () async {
      final (engine, ctx) = await start();
      final session = BreatheSession(sim: BreatheSim(leadIn: 0));
      final scene = BreatheScene(
        session: session,
        pip: pip,
        moteColor: const Color(0xFF7FC8C0),
        accentColor: const Color(0xFFE2C46E),
      );
      expect(scene.transparent, isTrue);
      expect(scene.defersCelebrations, isTrue);
      final before = engine.rendering.renderableCount;

      await scene.enter(ctx);
      expect(scene.isBuilt, isTrue);
      expect(engine.rendering.renderableCount, before + 2);

      final pixel = engine.rendering.renderables
          .whereType<PixelRenderable>()
          .single;
      expect(pixel.scaleX, 1, reason: 'empty lungs');
      for (var i = 0; i < 60 * 5; i++) {
        session.advance(1 / 60);
        scene.update(1 / 60);
        engine.systemManager.runUpdateCycle(1 / 60);
      }
      render(engine, viewport);
      expect(session.sim.phase, BreathPhase.holdIn);
      expect(pixel.scaleX, BreatheMotion.pipScale(1));
      expect(pixel.scaleY, pixel.scaleX);

      scene.exit();
      expect(engine.rendering.renderableCount, before);
      await scene.enter(ctx);
      expect(scene.isBuilt, isTrue);
      scene.exit();
      engine.stop();
      session.dispose();
    });

    test('breath scale is bigger when full, smaller with reduced motion', () {
      expect(BreatheMotion.pipScale(0), 1);
      expect(BreatheMotion.pipScale(1), greaterThan(1.1));
      expect(
        BreatheMotion.pipScale(1, reduceMotion: true),
        lessThan(BreatheMotion.pipScale(1)),
      );
      expect((BreatheMotion.pipSize(300, 3) / 16 * 3) % 1, closeTo(0, 1e-9));
    });

    test('session plays in and out sounds', () {
      final sfx = _Sfx();
      final session = BreatheSession(sfx: sfx, sim: BreatheSim(leadIn: 0));
      for (var i = 0; i < 60 * 17; i++) {
        session.advance(1 / 60);
      }
      expect(sfx.played, [Sfx.breatheIn, Sfx.breatheOut, Sfx.breatheIn]);
      session.dispose();
    });
  });
}
