import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/game/game_scene.dart';
import 'package:leveling_solo/core/game/haptics_service.dart';
import 'package:leveling_solo/core/game/sfx_service.dart';
import 'package:leveling_solo/features/games/glide/glide_game.dart';
import 'package:leveling_solo/features/games/glide/glide_painter.dart';
import 'package:leveling_solo/features/games/glide/glide_scene.dart';
import 'package:leveling_solo/features/games/glide/glide_sim.dart';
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

ScenePointer _pointer(ScenePointerPhase phase) => ScenePointer(
  phase: phase,
  pointer: 1,
  local: const Offset(200, 300),
  world: Offset.zero,
);

/// No branches of its own (tests place them).
const GlideConfig _quiet = GlideConfig(firstPair: 1e9);

/// A steady player: keeps the rider in the middle of the next gap.
void _steer(LeafGlideGame game) {
  final sim = game.sim;
  BranchPair? next;
  for (final p in sim.pairs) {
    if (p.x + 10 > sim.distance - 16) {
      next = p;
      break;
    }
  }
  final target = next == null ? 120.0 : sim.riderLineFor(next);
  if (sim.y > target && sim.vy > -20) game.tap();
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

  void frame(jge.Engine engine, LeafGlideGame game, LeafGlideScene scene) {
    game.advance(1 / 60);
    scene.update(1 / 60);
    engine.systemManager.runUpdateCycle(1 / 60);
  }

  int particles(jge.Engine engine) =>
      engine.rendering.renderables.whereType<jge.ParticleEmitter>().length;

  group('Leaf Glide scene', () {
    test('enters, runs, streaks, sparkles, bumps and exits cleanly', () async {
      final (engine, ctx) = await start();
      final game = LeafGlideGame(seed: 3, config: _quiet);
      final scene = LeafGlideScene(game: game, pip: pip)
        ..setInsets(top: 24, bottom: 16);
      final before = engine.rendering.renderableCount;

      await scene.enter(ctx);
      expect(scene.isBuilt, isTrue);
      expect(scene.renderableCount, 3);
      expect(engine.rendering.renderableCount, before + 3);
      expect(scene.face, PipExpression.happy);
      render(engine, viewport);

      // A tap starts the run: a gust with wind streaks.
      scene
        ..onPointer(_pointer(ScenePointerPhase.down))
        ..onPointer(_pointer(ScenePointerPhase.up));
      frame(engine, game, scene);
      expect(game.sim.started, isTrue);
      expect(game.sim.taps, 1);
      expect(particles(engine), 1, reason: 'wind streaks');
      render(engine, viewport);
      expect(scene.pip!.rotation, lessThan(0), reason: 'nose up');

      // A dew drop sparkles.
      final sim = game.sim;
      sim.placePair(
        x: sim.distance + 30,
        centre: sim.y - 9,
        gap: 110,
        dewY: sim.y - 9,
      );
      for (var i = 0; i < 60 && sim.dewCollected == 0; i++) {
        if (sim.y > 120 && sim.vy >= 0) game.tap();
        frame(engine, game, scene);
      }
      expect(sim.dewCollected, 1);
      expect(particles(engine), greaterThanOrEqualTo(1), reason: 'sparkles');
      render(engine, viewport);

      // A branch: a bump, Pip thinks and blinks.
      sim.placePair(x: sim.distance + 40, centre: 215, gap: 30);
      for (var i = 0; i < 120 && sim.hits == 0; i++) {
        if (sim.y > 100 && sim.vy >= 0) game.tap();
        frame(engine, game, scene);
      }
      expect(sim.hits, 1);
      expect(scene.face, PipExpression.thinking);
      final shown = <bool>{};
      for (var i = 0; i < 30; i++) {
        frame(engine, game, scene);
        shown.add(scene.pip!.visible);
        if (i % 10 == 0) render(engine, viewport);
      }
      expect(shown, {true, false}, reason: 'blinks');
      for (var i = 0; i < 90; i++) {
        frame(engine, game, scene);
      }
      expect(scene.pip!.visible, isTrue);
      expect(scene.face, PipExpression.happy);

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

    test('plays a whole run to the pile of leaves', () async {
      final (engine, ctx) = await start();
      final game = LeafGlideGame(seed: 8)..tap();
      final scene = LeafGlideScene(game: game, pip: pip);
      await scene.enter(ctx);
      for (var i = 0; i < 60 * 63 && !game.sim.isOver; i++) {
        _steer(game);
        frame(engine, game, scene);
        if (i % 120 == 0 || game.sim.phase == GlidePhase.finale) {
          render(engine, viewport);
        }
      }
      expect(game.sim.isOver, isTrue);
      expect(game.sim.endReason, GlideEndReason.time);
      expect(game.sim.score, greaterThan(10));
      expect(scene.face, PipExpression.cheer);
      scene.exit();
      engine.stop();
      game.dispose();
    });

    test('draws with reduced motion (no particles, no shake)', () async {
      final (engine, ctx) = await start(reduceMotion: true);
      final game = LeafGlideGame(seed: 1, config: _quiet)..tap();
      final scene = LeafGlideScene(game: game, pip: pip);
      await scene.enter(ctx);
      final sim = game.sim;
      sim
        ..placePair(x: 30, centre: sim.y - 9, gap: 110, dewY: sim.y - 9)
        ..placePair(x: 150, centre: 215, gap: 30);
      for (var i = 0; i < 60 * 4; i++) {
        if (sim.y > 120 && sim.vy >= 0) game.tap();
        frame(engine, game, scene);
        if (sim.inGrace) {
          expect(scene.pip!.visible, isTrue, reason: 'dims, no blinking');
          expect(scene.pip!.opacity, 0.6);
        }
      }
      render(engine, viewport);
      expect(sim.dewCollected, 1);
      expect(sim.hits, 1);
      expect(particles(engine), 0);
      scene.exit();
      engine.stop();
      game.dispose();
    });
  });

  group('Leaf Glide game', () {
    test('sounds and haptics for gusts, gaps, dew and hits', () {
      final sfx = _Sfx();
      final haptics = _Haptics();
      final game = LeafGlideGame(
        seed: 2,
        sfx: sfx,
        haptics: haptics,
        config: _quiet,
      );
      var hudChanges = 0;
      game.addListener(() => hudChanges++);

      game.tap();
      game.advance(1 / 60);
      expect(sfx.played, [Sfx.hop]);
      expect(haptics.felt, isEmpty, reason: 'no haptic on a gust');
      expect(game.effects.single.type, GlideEventType.gust);

      final sim = game.sim;
      sim.placePair(
        x: sim.distance + 30,
        centre: sim.y - 9,
        gap: 110,
        dewY: sim.y - 9,
      );
      for (var i = 0; i < 120 && sim.gapsPassed == 0; i++) {
        if (sim.y > 120 && sim.vy >= 0) game.tap();
        game.advance(1 / 60);
      }
      expect(sim.gapsPassed, 1);
      expect(sim.dewCollected, 1);
      expect(sfx.played.where((s) => s != Sfx.hop), [Sfx.mote]);
      expect(haptics.felt, ['light']);
      expect(
        game.effects.map((fx) => fx.type),
        containsAll([GlideEventType.dew, GlideEventType.gap]),
      );
      expect(game.passedAny, isTrue);

      // The grass: a soft bump.
      for (var i = 0; i < 400 && sim.hits == 0; i++) {
        game.advance(1 / 60);
      }
      expect(sfx.played.last, Sfx.tap);
      expect(haptics.felt.last, 'medium');
      expect(game.effects.last.ground, isTrue);
      expect(game.shake(), isNot(Offset.zero));
      expect(game.shake(reduceMotion: true), Offset.zero);
      expect(game.pipScale, isNot((1.0, 1.0)));
      expect(hudChanges, greaterThan(0));

      // Paused: nothing moves.
      game.paused = true;
      final clock = sim.clock;
      game
        ..tap()
        ..advance(1);
      expect(sim.clock, clock);
      game.paused = false;

      game.restart(seed: 5);
      expect(game.sim.phase, GlidePhase.ready);
      expect(game.sim.score, 0);
      expect(game.effects, isEmpty);
      expect(game.shake(), Offset.zero);
      game.dispose();
    });

    test("Pip's face follows the streak, hits and the end", () {
      final game = LeafGlideGame(seed: 9, config: _quiet)..tap();
      final sim = game.sim;
      expect(game.expression, PipExpression.happy);
      for (var n = 0; n < LeafGlideGame.cheerStreak; n++) {
        final pair = sim.placePair(x: sim.distance + 30, centre: 111, gap: 110);
        for (var i = 0; i < 240 && !pair.passed; i++) {
          if (sim.y > 120 && sim.vy >= 0) game.tap();
          game.advance(1 / 60);
        }
        if (n < LeafGlideGame.cheerStreak - 1) {
          expect(game.expression, PipExpression.happy);
        }
      }
      expect(sim.streak, LeafGlideGame.cheerStreak);
      expect(game.expression, PipExpression.cheer);

      // Into the grass: thinking while collisions are off.
      for (var i = 0; i < 400 && sim.hits == 0; i++) {
        game.advance(1 / 60);
      }
      expect(game.expression, PipExpression.thinking);
      expect(game.blinking, isTrue);
      game.dispose();

      final last = LeafGlideGame(
        config: const GlideConfig(firstPair: 1e9, hearts: 1),
      )..tap();
      for (var i = 0; i < 600 && !last.sim.isOver; i++) {
        last.advance(1 / 60);
      }
      expect(last.expression, PipExpression.sleepy);
      last.dispose();
    });

    test('scrolls slower with reduced motion, also after a restart', () {
      final game = LeafGlideGame(seed: 4)..slowScroll = true;
      expect(game.sim.speedScale, 0.85);
      game.restart();
      expect(game.sim.speedScale, 0.85);
      game.slowScroll = false;
      expect(game.sim.speedScale, 1);
      game.dispose();
    });
  });

  group('Leaf Glide view', () {
    test('keeps the art crisp and the play area between HUD and grass', () {
      final view = GlideView(
        viewport,
        devicePixelRatio: 3,
        topInset: 24,
        bottomInset: 16,
      );
      final c = view.config;
      expect((view.unit * 3) % 1, closeTo(0, 1e-9));
      expect((view.pipPixel * 3) % 1, closeTo(0, 1e-9));
      expect(view.pipSize, view.pipPixel * 16);
      expect(view.pipPixel, lessThanOrEqualTo(view.unit * 1.5));
      expect(view.ceilingY, greaterThanOrEqualTo(24 + GlideView.hudSpace));
      expect(
        view.groundY - view.ceilingY,
        closeTo(c.playHeight * view.unit, 1e-9),
      );
      expect(
        viewport.height - view.groundY,
        greaterThanOrEqualTo(GlideView.minGrass * view.unit + 16),
      );
      expect(view.screenY(0), view.ceilingY);
      expect(view.screenY(c.playHeight), view.groundY);
      expect(view.worldLeft + view.worldRight, greaterThanOrEqualTo(150));

      // Pip stands on the leaf, 24 units tall, and tilts with it.
      final sim = LeafGlideSim();
      final leaf = view.leafCentre(sim);
      expect(leaf.dx, view.column);
      final rect = view.pipRect(sim);
      expect(rect.bottom, closeTo(leaf.dy - c.pipLift * view.unit, 1e-9));
      expect(rect.height, closeTo(view.pipPixel * 16, 1e-9));
      expect(rect.center.dx, leaf.dx);
      expect(GlideView.tilted(rect.center, leaf, 0), rect.center);
      final tilted = GlideView.tilted(rect.center, leaf, -0.2);
      expect(tilted.dx, lessThan(rect.center.dx), reason: 'leans back');
      expect(
        (tilted - leaf).distance,
        closeTo((rect.center - leaf).distance, 1e-9),
      );

      // Tall phones give the spare height to the canopy and the grass;
      // wide windows show more of the course.
      final tall = GlideView(const Size(412, 915), devicePixelRatio: 2.625);
      expect(tall.ceilingY, greaterThan(GlideView.hudSpace));
      expect(tall.worldLeft + tall.worldRight, greaterThanOrEqualTo(150));
      final wide = GlideView(const Size(1400, 800));
      expect(wide.worldLeft + wide.worldRight, greaterThan(400));
      expect(wide.groundY, lessThanOrEqualTo(800));
    });
  });
}
