import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:just_signals/just_signals.dart';

import '../../features/pip/art/pip_image_cache.dart';
import 'camera_shake.dart';
import 'engine_reset.dart';
import 'game_scene.dart';
import 'haptics_service.dart';
import 'sfx_service.dart';

/// State of the game engine.
enum GameHostStatus {
  /// Engine features are turned off (tests, or not supported here).
  disabled,

  /// Not started yet.
  idle,

  /// Initialising.
  warming,

  /// Ready to run scenes.
  ready,

  /// Initialisation failed: screens show their Flutter fallbacks.
  unavailable,
}

/// Permission to run one scene; release it with [GameHost.exit].
class SceneLease {
  SceneLease(this.scene);

  final GameScene scene;

  bool _active = true;

  /// False once the scene was exited or another scene took the engine.
  bool get isActive => _active;
}

/// Owns the single just_game_engine instance and the scene using it.
///
/// The engine is initialised once for the app's lifetime ([warmUp], usually
/// scheduled shortly after launch with [scheduleWarmUp]) and never disposed.
/// Only one scene runs at a time: [enter] ends the current scene, clears the
/// engine and starts the new one; [exit] ends it and stops the engine loop.
///
/// With [enabled] false (tests, unsupported platforms) the status stays
/// [GameHostStatus.disabled] and [enter] returns null, so screens show their
/// Flutter fallbacks.
class GameHost {
  GameHost({
    this.enabled = true,
    PipImageCache? pipImages,
    SfxService? sfx,
    HapticsService? haptics,
  }) : pipImages = pipImages ?? PipImageCache(),
       sfx = sfx ?? SfxService(),
       haptics = haptics ?? HapticsService(),
       status = Signal<GameHostStatus>(
         enabled ? GameHostStatus.idle : GameHostStatus.disabled,
       ) {
    this.sfx.attachHost(this);
  }

  /// Name of the per-frame update task that drives the active scene.
  static const String updateTask = 'scene';

  /// Longest step a scene is updated with (a hitch never skips far ahead).
  static const double maxStep = 1 / 20;

  final bool enabled;

  /// Handed to scenes in their [SceneContext].
  final PipImageCache pipImages;
  final SfxService sfx;
  final HapticsService haptics;

  final Signal<GameHostStatus> status;

  /// The scene holding (or being given) the engine, if any.
  final Signal<GameScene?> activeScene = Signal<GameScene?>(null);

  Future<bool>? _warmUp;
  Timer? _warmUpTimer;
  SceneLease? _lease;

  /// The host's engine (initialised once [status] is ready). Scenes draw on
  /// it through its stage (`engine.stage`).
  late final jge.Engine engine = jge.Engine();

  bool get isReady => status.value == GameHostStatus.ready;

  /// Initialises the engine once for the app's lifetime. Safe to call often:
  /// every call returns the same result.
  Future<bool> warmUp() {
    if (!enabled) return Future<bool>.value(false);
    return _warmUp ??= _initialize();
  }

  /// Warms the engine up after [delay], off the launch path. Call it once
  /// after the app's first frame.
  void scheduleWarmUp({Duration delay = const Duration(seconds: 2)}) {
    if (!enabled || _warmUp != null || _warmUpTimer != null) return;
    _warmUpTimer = Timer(delay, () => unawaited(warmUp()));
  }

  Future<bool> _initialize() async {
    _warmUpTimer?.cancel();
    _warmUpTimer = null;
    status.value = GameHostStatus.warming;
    var ok = false;
    try {
      final engine = this.engine;
      // Throws an EngineInitException (after undoing what it built) when a
      // stage of the start fails.
      if (!engine.isInitialized) await engine.initialize();
      ok = engine.isInitialized;
      if (ok) engine.rendering.backgroundColor = EngineReset.transparent;
    } catch (error, stack) {
      _report(error, stack, 'initialising the game engine');
      ok = false;
    }
    status.value = ok ? GameHostStatus.ready : GameHostStatus.unavailable;
    if (ok) unawaited(sfx.preload());
    return ok;
  }

  /// Starts [scene] in a surface of [viewport] logical pixels, ending any
  /// other scene first. Returns null when the engine is not available, when
  /// the scene failed to enter, or when another scene took over meanwhile.
  ///
  /// [devicePixelRatio] picks the crisp zoom for [GameScene.worldSize];
  /// [reduceMotion] defaults to the platform's accessibility setting.
  Future<SceneLease?> enter(
    GameScene scene, {
    required Size viewport,
    double devicePixelRatio = 1,
    bool? reduceMotion,
  }) async {
    if (!enabled) return null;
    if (!isReady && !await warmUp()) return null;
    final engine = this.engine;
    final previous = _lease;
    if (previous != null) _end(previous);

    final lease = SceneLease(scene);
    _lease = lease;
    // Set now so surfaces that lost the engine never see it free while the
    // new scene is loading.
    activeScene.value = scene;
    EngineReset.clear(engine);
    _layout(engine, scene, viewport, devicePixelRatio);
    engine.systemManager
      ..unregisterUpdateTask(updateTask)
      ..registerUpdateTask(updateTask, (dt) => _update(lease, dt));

    final ctx = SceneContext(
      engine: engine,
      viewport: viewport,
      pipImages: pipImages,
      sfx: sfx,
      haptics: haptics,
      reduceMotion: reduceMotion ?? _platformReduceMotion,
    );
    try {
      await scene.enter(ctx);
    } catch (error, stack) {
      _report(error, stack, 'entering ${scene.runtimeType}');
      exit(lease);
      return null;
    }
    if (!identical(_lease, lease)) return null;
    if (!engine.isRunning) {
      if (engine.isPaused) engine.stop();
      engine.start();
    }
    return lease;
  }

  /// Ends the scene that holds [lease]. Does nothing if the lease already
  /// ended (another scene took over).
  void exit(SceneLease lease) {
    if (!identical(_lease, lease)) {
      lease._active = false;
      return;
    }
    _end(lease);
    _lease = null;
    activeScene.value = null;
  }

  /// Applies a new surface size to the scene holding [lease].
  void resize(SceneLease lease, Size viewport, {double devicePixelRatio = 1}) {
    if (!identical(_lease, lease) || !isReady) return;
    _layout(engine, lease.scene, viewport, devicePixelRatio);
    lease.scene.onResize(viewport);
  }

  /// Whether [lease] currently holds the engine.
  bool holds(SceneLease lease) => identical(_lease, lease) && lease.isActive;

  /// The zoom (logical pixels per world unit) that fits [world] into
  /// [viewport] with a whole number of physical pixels per world unit.
  static double pixelZoom(Size viewport, Size world, double devicePixelRatio) {
    final ratio = devicePixelRatio > 0 ? devicePixelRatio : 1.0;
    if (world.isEmpty || viewport.isEmpty) return 1;
    final fit = math.min(
      viewport.width * ratio / world.width,
      viewport.height * ratio / world.height,
    );
    return math.max(1, fit.floor()) / ratio;
  }

  void _layout(jge.Engine engine, GameScene scene, Size viewport, double dpr) {
    final camera = engine.rendering.camera;
    final world = scene.worldSize;
    final zoom = world == null
        ? 1.0
        : scene.fillsSurface && !world.isEmpty
        ? math.min(viewport.width / world.width, viewport.height / world.height)
        : pixelZoom(viewport, world, dpr);
    camera
      ..maxZoom = math.max(camera.maxZoom, zoom)
      ..minZoom = math.min(camera.minZoom, zoom)
      ..zoom = zoom
      ..viewportSize = viewport;
  }

  void _update(SceneLease lease, double dt) {
    if (!identical(_lease, lease)) return;
    final step = math.min(dt, maxStep);
    // Before the scene and while it is paused too, as the engine's own
    // camera shake ran in 1.x.
    engine.cameraShake.update(step);
    final scene = lease.scene;
    if (scene.paused) return;
    try {
      scene.update(step);
    } catch (error, stack) {
      _report(error, stack, 'updating ${scene.runtimeType}');
    }
  }

  void _end(SceneLease lease) {
    lease._active = false;
    final engine = this.engine;
    try {
      lease.scene.exit();
    } catch (error, stack) {
      _report(error, stack, 'exiting ${lease.scene.runtimeType}');
    }
    if (!engine.isInitialized) return;
    engine.systemManager.unregisterUpdateTask(updateTask);
    EngineReset.clear(engine);
    if (engine.isRunning || engine.isPaused) engine.stop();
  }

  static bool get _platformReduceMotion =>
      PlatformDispatcher.instance.accessibilityFeatures.disableAnimations;

  static void _report(Object error, StackTrace stack, String context) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'game host',
        context: ErrorDescription(context),
      ),
    );
  }
}
