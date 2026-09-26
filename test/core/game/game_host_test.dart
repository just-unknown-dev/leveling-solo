import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_solo/core/game/game_host.dart';
import 'package:leveling_solo/core/game/game_scene.dart';
import 'package:leveling_solo/core/game/game_surface.dart';

/// A scene that adds a renderable, a still-emitting particle emitter and a
/// long tween, and records what the host does with it.
class _ProbeScene extends GameScene {
  _ProbeScene({this.see = false, this.world, this.failOnEnter = false});

  final bool see;
  final Size? world;
  final bool failOnEnter;

  int entered = 0;
  int exited = 0;
  int updates = 0;
  double lastDt = 0;
  final List<Size> resizes = [];
  final List<ScenePointer> pointers = [];
  SceneContext? ctx;
  late jge.RectangleRenderable box;
  late jge.ParticleEmitter emitter;

  @override
  bool get transparent => see;

  @override
  Size? get worldSize => world;

  @override
  Future<void> enter(SceneContext ctx) async {
    if (failOnEnter) throw StateError('broken scene');
    this.ctx = ctx;
    entered++;
    final engine = ctx.engine;
    engine.rendering.addRenderable(
      box = jge.RectangleRenderable(
        size: const Size(10, 10),
        fillColor: const Color(0xFFFFFFFF),
      ),
    );
    engine.rendering.addManagedEmitter(
      emitter = jge.ParticleEffects.sparkle(position: jge.Vector3.zero()),
    );
    engine.animation.addAnimation(
      jge.TweenAnimation<double>(
        start: 0,
        end: 1,
        lerp: (a, b, t) => a + (b - a) * t,
        onUpdate: (_) {},
        duration: 60,
      ),
    );
  }

  @override
  void update(double dt) {
    updates++;
    lastDt = dt;
  }

  @override
  void onResize(Size viewport) => resizes.add(viewport);

  @override
  void onPointer(ScenePointer pointer) => pointers.add(pointer);

  @override
  void exit() => exited++;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(jge.Engine.resetInstance);

  const viewport = Size(360, 640);

  void step(GameHost host, [double dt = 1 / 60]) =>
      host.engine.systemManager.runUpdateCycle(dt);

  group('GameHost', () {
    test('a disabled host never warms up or gives a lease', () async {
      final host = GameHost(enabled: false);
      expect(host.status.value, GameHostStatus.disabled);
      expect(await host.warmUp(), isFalse);
      expect(await host.enter(_ProbeScene(), viewport: viewport), isNull);
      expect(host.status.value, GameHostStatus.disabled);
      expect(host.activeScene.value, isNull);
      expect(jge.Engine().isInitialized, isFalse);
    });

    test('warm-up runs once and makes the host ready', () async {
      final host = GameHost();
      expect(host.status.value, GameHostStatus.idle);
      final first = host.warmUp();
      expect(host.status.value, GameHostStatus.warming);
      expect(identical(host.warmUp(), first), isTrue);
      expect(await first, isTrue);
      expect(host.status.value, GameHostStatus.ready);
      expect(host.engine.isInitialized, isTrue);
      expect(host.engine.rendering.backgroundColor.a, 0);
    });

    test('one scene at a time; switching clears the engine', () async {
      final host = GameHost();
      final a = _ProbeScene();
      final b = _ProbeScene();
      final engine = jge.Engine();

      final leaseA = await host.enter(a, viewport: viewport);
      expect(leaseA, isNotNull);
      expect(leaseA!.isActive, isTrue);
      expect(host.holds(leaseA), isTrue);
      expect(host.activeScene.value, same(a));
      expect(engine.isRunning, isTrue);
      expect(engine.rendering.renderables, containsAll([a.box, a.emitter]));
      expect(engine.animation.animationCount, 1);
      step(host);
      expect(a.updates, 1);

      final leaseB = await host.enter(b, viewport: viewport);
      expect(leaseB!.isActive, isTrue);
      expect(leaseA.isActive, isFalse);
      expect(a.exited, 1);
      expect(host.activeScene.value, same(b));
      // A's renderable, emitter and tween are gone; B's are there.
      expect(engine.rendering.renderables, isNot(contains(a.box)));
      expect(engine.rendering.renderables, isNot(contains(a.emitter)));
      expect(engine.rendering.renderables, containsAll([b.box, b.emitter]));
      expect(engine.rendering.renderableCount, 2);
      expect(engine.animation.animationCount, 1);
      step(host);
      expect(a.updates, 1);
      expect(b.updates, 1);

      // The stale lease cannot end B.
      host.exit(leaseA);
      expect(host.activeScene.value, same(b));
      expect(b.exited, 0);

      host.exit(leaseB);
      expect(b.exited, 1);
      expect(leaseB.isActive, isFalse);
      expect(host.activeScene.value, isNull);
      expect(engine.isRunning, isFalse);
      expect(engine.rendering.renderableCount, 0);
      expect(engine.animation.animationCount, 0);
      // The update task is gone too.
      step(host);
      expect(b.updates, 1);
    });

    test('paused scenes are not updated and steps are capped', () async {
      final host = GameHost();
      final scene = _ProbeScene();
      await host.enter(scene, viewport: viewport);
      scene.paused = true;
      step(host);
      expect(scene.updates, 0);
      scene.paused = false;
      step(host, 0.5);
      expect(scene.updates, 1);
      expect(scene.lastDt, GameHost.maxStep);
    });

    test(
      'backgrounds start transparent; world sizes get a crisp zoom',
      () async {
        final host = GameHost();
        final scene = _ProbeScene(world: const Size(180, 320));
        final lease = await host.enter(
          scene,
          viewport: const Size(390, 844),
          devicePixelRatio: 2.625,
        );
        final camera = host.engine.rendering.camera;
        expect(host.engine.rendering.backgroundColor.a, 0);
        // 5 physical pixels per world unit.
        expect(camera.zoom, closeTo(5 / 2.625, 1e-9));
        expect(scene.ctx!.viewport, const Size(390, 844));

        host.resize(lease!, const Size(780, 844), devicePixelRatio: 2.625);
        expect(scene.resizes, [const Size(780, 844)]);
        expect(camera.zoom, closeTo(6 / 2.625, 1e-9));
        expect(camera.viewportSize, const Size(780, 844));
      },
    );

    test('pixel zoom is whole physical pixels per world unit', () {
      expect(
        GameHost.pixelZoom(const Size(360, 640), const Size(180, 320), 1),
        2,
      );
      expect(
        GameHost.pixelZoom(const Size(360, 640), const Size(180, 320), 3),
        2,
      );
      expect(
        GameHost.pixelZoom(const Size(100, 100), const Size(180, 320), 1),
        1,
      );
      expect(
        GameHost.pixelZoom(const Size(411, 891), const Size(180, 320), 2.75),
        closeTo(6 / 2.75, 1e-9),
      );
    });

    test('a scene that fails to enter gives the engine back', () async {
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previous);

      final host = GameHost();
      final lease = await host.enter(
        _ProbeScene(failOnEnter: true),
        viewport: viewport,
      );
      expect(lease, isNull);
      expect(host.activeScene.value, isNull);
      expect(host.engine.isRunning, isFalse);
      expect(errors, hasLength(1));
    });
  });

  group('GameSurface', () {
    testWidgets('shows the fallback while the engine is off', (tester) async {
      final host = GameHost(enabled: false);
      await tester.pumpWidget(
        MaterialApp(
          home: GameSurface(
            scene: _ProbeScene(),
            host: host,
            fallback: const Text('fallback'),
            overlay: const Align(child: Text('hud')),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('fallback'), findsOneWidget);
      expect(find.text('hud'), findsOneWidget);
      expect(find.byType(jge.GameWidget), findsNothing);
    });

    testWidgets('runs the scene, forwards pointers and gives the engine back', (
      tester,
    ) async {
      final host = GameHost();
      await tester.runAsync(host.warmUp);
      final scene = _ProbeScene();
      await tester.pumpWidget(
        MaterialApp(
          home: GameSurface(
            scene: scene,
            host: host,
            fallback: const Text('fallback'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(jge.GameWidget), findsOneWidget);
      expect(find.text('fallback'), findsNothing);
      expect(host.activeScene.value, same(scene));
      expect(scene.ctx!.viewport, const Size(800, 600));

      await tester.tapAt(const Offset(500, 300));
      expect(scene.pointers.map((p) => p.phase), [
        ScenePointerPhase.down,
        ScenePointerPhase.up,
      ]);
      // World origin is the centre of the surface.
      expect(scene.pointers.first.world, const Offset(100, 0));

      await tester.pumpWidget(const SizedBox());
      expect(scene.exited, 1);
      expect(host.activeScene.value, isNull);
      expect(host.engine.isRunning, isFalse);
    });

    testWidgets('lets go of the engine when its route is covered', (
      tester,
    ) async {
      final host = GameHost();
      await tester.runAsync(host.warmUp);
      final scene = _ProbeScene();
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          home: GameSurface(
            scene: scene,
            host: host,
            fallback: const Text('fallback'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(host.activeScene.value, same(scene));

      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const Text('page')),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(host.activeScene.value, isNull);
      expect(scene.exited, 1);

      navigator.currentState!.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(host.activeScene.value, same(scene));
      expect(scene.entered, 2);

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('an interrupted surface takes the engine back when free', (
      tester,
    ) async {
      final host = GameHost();
      await tester.runAsync(host.warmUp);
      final scene = _ProbeScene();
      await tester.pumpWidget(
        MaterialApp(
          home: GameSurface(
            scene: scene,
            host: host,
            fallback: const Text('fallback'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      // Something else (a celebration) takes the engine.
      final other = _ProbeScene(see: true);
      final lease = await host.enter(other, viewport: const Size(10, 10));
      await tester.pump();
      expect(find.text('fallback'), findsOneWidget);
      expect(host.activeScene.value, same(other));

      host.exit(lease!);
      await tester.pump();
      await tester.pump();
      expect(host.activeScene.value, same(scene));
      expect(find.byType(jge.GameWidget), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
    });
  });
}
