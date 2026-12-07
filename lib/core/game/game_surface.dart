import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:just_di/just_di.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;

import 'camera_shake.dart';
import 'game_host.dart';
import 'game_scene.dart';

/// Shows a [GameScene] rendered by the game engine.
///
/// The engine surface is mounted only while the engine is ready and this
/// route is the current one (so two routes never both mount a GameWidget).
/// Otherwise [fallback] is shown. [overlay] (a HUD) is drawn on top either
/// way. When [interactive] is false pointers pass through to widgets below.
///
/// The surface asks [GameHost] for the engine when it becomes visible and
/// the engine is free (warming the engine up first if needed), and gives it
/// back when it is disposed, its route is covered or its tab is hidden. If
/// another scene takes the engine the surface shows [fallback] and takes the
/// engine back once it is free again.
class GameSurface extends StatefulWidget {
  const GameSurface({
    super.key,
    required this.scene,
    required this.fallback,
    this.overlay,
    this.interactive = true,
    this.host,
  });

  final GameScene scene;
  final Widget fallback;
  final Widget? overlay;
  final bool interactive;

  /// Defaults to the registered [GameHost].
  final GameHost? host;

  @override
  State<GameSurface> createState() => _GameSurfaceState();
}

class _GameSurfaceState extends State<GameSurface> {
  late final GameHost _host = widget.host ?? JustDi.get<GameHost>();

  SceneLease? _lease;
  bool _entering = false;
  bool _syncScheduled = false;
  bool _disposed = false;

  /// Route current, tab shown.
  bool _visible = false;
  Size _size = Size.zero;
  double _devicePixelRatio = 1;
  bool _reduceMotion = false;

  bool get _wanted => _visible && !_size.isEmpty && _size.isFinite;

  @override
  void initState() {
    super.initState();
    _host.status.addListener(_scheduleSync);
    _host.activeScene.addListener(_onActiveScene);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    _visible =
        (route?.isCurrent ?? true) && TickerMode.valuesOf(context).enabled;
    _devicePixelRatio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _scheduleSync();
  }

  @override
  void didUpdateWidget(GameSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.scene, widget.scene)) {
      // A build follows, so no setState here.
      final lease = _lease;
      _lease = null;
      if (lease != null) _host.exit(lease);
      _scheduleSync();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _host.status.removeListener(_scheduleSync);
    _host.activeScene.removeListener(_onActiveScene);
    final lease = _lease;
    _lease = null;
    if (lease != null) _host.exit(lease);
    super.dispose();
  }

  /// Another scene took the engine, or the engine became free. Handled in a
  /// microtask: this can fire while another surface is being disposed, when
  /// the widget tree is locked.
  void _onActiveScene() => _scheduleSync();

  void _scheduleSync() {
    if (_syncScheduled || _disposed) return;
    _syncScheduled = true;
    scheduleMicrotask(() {
      _syncScheduled = false;
      unawaited(_sync());
    });
  }

  void _release() {
    final lease = _lease;
    if (lease == null) return;
    _host.exit(lease);
    if (mounted) setState(() => _lease = null);
  }

  Future<void> _sync() async {
    if (_disposed || !mounted) return;
    if (!_wanted) {
      _release();
      return;
    }
    switch (_host.status.value) {
      case GameHostStatus.idle:
        unawaited(_host.warmUp()); // The status listener syncs again.
        return;
      case GameHostStatus.disabled ||
          GameHostStatus.warming ||
          GameHostStatus.unavailable:
        _release();
        return;
      case GameHostStatus.ready:
        break;
    }
    final current = _lease;
    if (current != null) {
      if (current.isActive) return;
      setState(() => _lease = null);
    }
    // Take the engine only when it is free, so two visible surfaces never
    // keep taking it from each other.
    if (_entering || _host.activeScene.value != null) return;

    _entering = true;
    final scene = widget.scene;
    final size = _size;
    final SceneLease? lease;
    try {
      lease = await _host.enter(
        scene,
        viewport: size,
        devicePixelRatio: _devicePixelRatio,
        reduceMotion: _reduceMotion,
      );
    } finally {
      _entering = false;
    }
    if (lease == null) return;
    if (_disposed ||
        !mounted ||
        !identical(scene, widget.scene) ||
        !_wanted ||
        !lease.isActive) {
      _host.exit(lease);
      _scheduleSync();
      return;
    }
    setState(() => _lease = lease);
    if (size != _size) {
      _host.resize(lease, _size, devicePixelRatio: _devicePixelRatio);
    }
  }

  void _onLayout(Size size) {
    if (size == _size) return;
    _size = size;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed || _size != size) return;
      final lease = _lease;
      if (lease != null && lease.isActive && _wanted) {
        _host.resize(lease, size, devicePixelRatio: _devicePixelRatio);
      } else {
        _scheduleSync();
      }
    });
  }

  void _forward(PointerEvent event, ScenePointerPhase phase) {
    final lease = _lease;
    if (lease == null || !_host.holds(lease)) return;
    final engine = _host.engine;
    final camera = engine.camera.mainCamera;
    lease.scene.onPointer(
      ScenePointer(
        phase: phase,
        pointer: event.pointer,
        local: event.localPosition,
        // A screen shake moves the picture, not where the player touched.
        world: engine.cameraShake.steady(
          () => camera.screenToWorld(event.localPosition),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _onLayout(constraints.biggest);
        final lease = _lease;
        final running = lease != null && lease.isActive && _host.isReady;
        final overlay = widget.overlay;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (running) ...[
              // The engine's own focus and pointer handling stay unused:
              // pointers reach the scene through the listener below.
              IgnorePointer(
                child: ExcludeFocus(
                  child: jge.GameWidget(engine: _host.engine, showFPS: false),
                ),
              ),
              if (widget.interactive)
                Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (e) => _forward(e, ScenePointerPhase.down),
                  onPointerMove: (e) => _forward(e, ScenePointerPhase.move),
                  onPointerUp: (e) => _forward(e, ScenePointerPhase.up),
                  onPointerCancel: (e) => _forward(e, ScenePointerPhase.cancel),
                ),
            ] else
              widget.fallback,
            ?overlay,
          ],
        );
      },
    );
  }
}
