import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/game/game_scene.dart';
import 'package:leveling_solo/core/game/haptics_service.dart';
import 'package:leveling_solo/core/game/sfx_service.dart';
import 'package:leveling_solo/features/games/lantern/lantern_game.dart';
import 'package:leveling_solo/features/games/lantern/lantern_painter.dart';
import 'package:leveling_solo/features/games/lantern/lantern_scene.dart';
import 'package:leveling_solo/features/games/lantern/lantern_sim.dart';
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

/// Advances [game] until [done] (at most [seconds]), 60 frames a second.
void runUntil(
  LanternEchoGame game,
  bool Function() done, {
  double seconds = 30,
  void Function()? each,
}) {
  for (var i = 0; i < seconds * 60 && !done(); i++) {
    game.advance(1 / 60);
    each?.call();
  }
}

/// Plays the sequence, then echoes it back.
void echoRound(LanternEchoGame game, {void Function()? each}) {
  runUntil(game, () => game.sim.phase == LanternPhase.input, each: each);
  for (final lantern in game.sim.sequence) {
    game.tap(lantern);
  }
}

Lantern other(Lantern lantern) =>
    Lantern.values[(lantern.index + 1) % Lantern.values.length];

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

  int particles(jge.Engine engine) =>
      engine.rendering.renderables.whereType<jge.ParticleEmitter>().length;

  group('Lantern Echo scene', () {
    test('enters, plays, shimmers and exits cleanly', () async {
      final (engine, ctx) = await start();
      final game = LanternEchoGame(seed: 3);
      final scene = LanternEchoScene(game: game, pip: pip)
        ..setInsets(top: 24, bottom: 16);
      final before = engine.rendering.renderableCount;

      await scene.enter(ctx);
      expect(scene.isBuilt, isTrue);
      expect(scene.renderableCount, 3);
      expect(engine.rendering.renderableCount, before + 3);
      expect(scene.face, PipExpression.thinking, reason: 'watching');
      render(engine, viewport);

      void frame() {
        scene.update(1 / 60);
        engine.systemManager.runUpdateCycle(1 / 60);
      }

      // The lanterns play (lit, with their halos), then it is Pip's turn.
      var sawLit = false;
      runUntil(
        game,
        () => game.sim.phase == LanternPhase.input,
        each: () {
          frame();
          if (game.sim.litMask != 0 && !sawLit) {
            sawLit = true;
            render(engine, viewport);
          }
        },
      );
      expect(sawLit, isTrue);
      frame();
      expect(scene.face, PipExpression.happy);

      // Echoing a lantern and completing a round shimmer.
      game.tap(game.sim.sequence.single);
      frame();
      expect(particles(engine), greaterThanOrEqualTo(Lantern.values.length));
      expect(scene.face, PipExpression.cheer);
      render(engine, viewport);
      for (var i = 0; i < 30; i++) {
        game.advance(1 / 60);
        frame();
      }
      render(engine, viewport);

      // A mistake: Pip thinks, the lantern flickers.
      runUntil(game, () => game.sim.phase == LanternPhase.input, each: frame);
      game.tap(other(game.sim.sequence.first));
      frame();
      expect(game.sim.phase, LanternPhase.mistake);
      expect(scene.face, PipExpression.thinking);
      render(engine, viewport);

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
      final game = LanternEchoGame(
        seed: 8,
        config: const LanternConfig(maxRounds: 4),
      );
      final scene = LanternEchoScene(game: game, pip: pip);
      await scene.enter(ctx);
      var frames = 0;
      void frame() {
        scene.update(1 / 60);
        engine.systemManager.runUpdateCycle(1 / 60);
        if (frames++ % 20 == 0) render(engine, viewport);
      }

      for (var r = 0; r < 4; r++) {
        echoRound(game, each: frame);
      }
      runUntil(game, () => game.sim.isOver, each: frame);
      expect(game.sim.isOver, isTrue);
      expect(game.sim.endReason, LanternEndReason.perfect);
      expect(game.sim.score, 4);
      frame();
      expect(scene.face, PipExpression.cheer);
      render(engine, viewport);
      scene.exit();
      engine.stop();
      game.dispose();
    });

    test('draws with reduced motion (no particles)', () async {
      final (engine, ctx) = await start(reduceMotion: true);
      final game = LanternEchoGame(seed: 1)..slowPlayback = true;
      final scene = LanternEchoScene(game: game, pip: pip);
      await scene.enter(ctx);
      void frame() {
        scene.update(1 / 60);
        engine.systemManager.runUpdateCycle(1 / 60);
      }

      echoRound(game, each: frame);
      frame();
      render(engine, viewport);
      runUntil(game, () => game.sim.phase == LanternPhase.input, each: frame);
      game.tap(other(game.sim.sequence.first));
      frame();
      render(engine, viewport);
      expect(particles(engine), 0);
      expect(game.pipHop(reduceMotion: true), 0);
      expect(game.pipScale(reduceMotion: true), (1.0, 1.0));
      scene.exit();
      engine.stop();
      game.dispose();
    });
  });

  group('Lantern Echo game', () {
    test('chimes, haptics and effects', () {
      final sfx = _Sfx();
      final haptics = _Haptics();
      final game = LanternEchoGame(seed: 2, sfx: sfx, haptics: haptics);
      var hudChanges = 0;
      game.addListener(() => hudChanges++);

      // Each lantern of the playback chimes its own note.
      runUntil(game, () => game.sim.phase == LanternPhase.input);
      final first = game.sim.sequence.single;
      expect(sfx.played, [LanternEchoGame.chimeOf(first)]);
      expect(haptics.felt, isEmpty);

      // A tap chimes at once, with a selection tick; the round is done.
      game.tap(first);
      expect(sfx.played.last, LanternEchoGame.chimeOf(first));
      expect(haptics.felt, ['selection', 'light']);
      expect(
        game.effects.map((fx) => fx.type),
        containsAll([LanternEventType.echo, LanternEventType.roundComplete]),
      );
      expect(game.completedAny, isTrue);
      expect(game.pipHop(), greaterThanOrEqualTo(0));
      game.advance(0.1);
      expect(game.pipHop(), greaterThan(0), reason: 'Pip hops');
      expect(game.expression, PipExpression.cheer);

      // While the lanterns play, taps only nudge.
      runUntil(game, () => game.sim.phase == LanternPhase.watch);
      final played = sfx.played.length;
      game.tap(Lantern.moon);
      expect(game.waiting, isTrue);
      expect(sfx.played, hasLength(played), reason: 'no chime');
      game.advance(0.03);
      expect(game.sway(Lantern.moon), isNot(0));
      expect(game.sway(Lantern.moon, reduceMotion: true), 0);
      expect(game.sway(Lantern.leaf), 0);
      for (var i = 0; i < 30; i++) {
        game.advance(1 / 60);
      }
      expect(game.waiting, isFalse);

      // A mistake: the tap sound and a firmer tick.
      runUntil(game, () => game.sim.phase == LanternPhase.input);
      game.tap(other(game.sim.sequence.first));
      expect(sfx.played.last, Sfx.tap);
      expect(haptics.felt.last, 'medium');
      expect(game.expression, PipExpression.thinking);
      game.advance(0.1);
      expect(game.pipScale(), isNot((1.0, 1.0)));
      expect(hudChanges, greaterThan(0));

      // One chime per lantern.
      expect(
        {for (final l in Lantern.values) LanternEchoGame.chimeOf(l)},
        {Sfx.lantern1, Sfx.lantern2, Sfx.lantern3, Sfx.lantern4},
      );

      // Paused: nothing moves or counts.
      game.paused = true;
      final clock = game.sim.clock;
      game
        ..tap(Lantern.leaf)
        ..advance(1);
      expect(game.sim.clock, clock);
      game.paused = false;

      game.restart(seed: 5);
      expect(game.sim.phase, LanternPhase.watch);
      expect(game.sim.score, 0);
      expect(game.sim.hearts, 3);
      expect(game.effects, isEmpty);
      game.dispose();
    });

    test("Pip's face follows the phase", () {
      final game = LanternEchoGame(
        seed: 9,
        config: const LanternConfig(hearts: 1),
      );
      expect(game.expression, PipExpression.thinking);
      runUntil(game, () => game.sim.phase == LanternPhase.input);
      expect(game.expression, PipExpression.happy);
      game.tap(other(game.sim.sequence.first));
      expect(game.expression, PipExpression.thinking);
      runUntil(game, () => game.sim.isOver);
      expect(game.sim.endReason, LanternEndReason.hearts);
      expect(game.expression, PipExpression.happy);
      expect(game.playing, isFalse);
      game.dispose();
    });

    test('plays slower with reduced motion, also after a restart', () {
      final game = LanternEchoGame(seed: 4)..slowPlayback = true;
      expect(game.sim.playbackScale, 1.2);
      game.restart();
      expect(game.sim.playbackScale, 1.2);
      game.slowPlayback = false;
      expect(game.sim.playbackScale, 1);
      game.dispose();
    });
  });

  group('Lantern Echo view', () {
    test('keeps the art crisp, the buttons big and apart', () {
      for (final (size, dpr) in [
        (viewport, 3.0),
        (viewport, 1.0),
        (const Size(390, 844), 2.0),
        (const Size(412, 915), 2.625),
        (const Size(800, 400), 1.0),
        (const Size(1280, 800), 1.5),
      ]) {
        final view = LanternView(
          size,
          devicePixelRatio: dpr,
          topInset: 24,
          bottomInset: 16,
        );
        final why = '$size @$dpr';
        expect((view.unit * dpr) % 1, closeTo(0, 1e-9), reason: why);
        expect((view.pipPixel * dpr) % 1, closeTo(0, 1e-9), reason: why);
        expect(view.pipSize, view.pipPixel * 16);
        expect(view.pipPixel, lessThanOrEqualTo(view.unit * 1.5));

        final targets = [for (final l in Lantern.values) view.target(l)];
        for (var i = 0; i < targets.length; i++) {
          final t = targets[i];
          expect(t.width, greaterThanOrEqualTo(96), reason: why);
          expect(t.height, greaterThanOrEqualTo(96), reason: why);
          final lantern = view.lanternRect(Lantern.values[i]);
          expect(
            t.overlaps(lantern),
            isTrue,
            reason: '$why: the button covers its lantern',
          );
          for (var j = i + 1; j < targets.length; j++) {
            expect(t.overlaps(targets[j]), isFalse, reason: '$why $i/$j');
          }
          // Below the HUD; on phones clear of Pip too (a short landscape
          // window has no room between the lower lanterns).
          expect(t.top, greaterThanOrEqualTo(24 + LanternView.hudSpace - 1));
          if (size.height > size.width) {
            expect(t.overlaps(view.pipRect()), isFalse, reason: why);
          }
        }
        // Pip sits on the grass, between the lower lanterns.
        final pipRect = view.pipRect();
        expect(pipRect.bottom, closeTo(view.grassY, 0.5));
        expect(pipRect.center.dx, closeTo(size.width / 2, 1));
        expect(pipRect.bottom, lessThanOrEqualTo(size.height));
      }

      // The mockup: a 390×844 phone draws the art at 2x.
      final mockup = LanternView(const Size(390, 844), devicePixelRatio: 2);
      expect(mockup.unit, 2);
      expect(mockup.left, 0);
      expect(mockup.pipSize, 48);
      expect(mockup.grassY, closeTo(684, 8));
    });
  });
}
