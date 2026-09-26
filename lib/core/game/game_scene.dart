import 'dart:ui';

import 'package:just_game_engine/just_game_engine.dart' as jge;

import '../../features/pip/art/pip_image_cache.dart';
import 'haptics_service.dart';
import 'sfx_service.dart';

/// Phase of a pointer event forwarded to a scene.
enum ScenePointerPhase { down, move, up, cancel }

/// A pointer event from [GameSurface]'s input overlay.
///
/// The engine's own input handling is unreliable, so surfaces read pointers
/// with a Flutter `Listener` and hand them to the scene.
class ScenePointer {
  const ScenePointer({
    required this.phase,
    required this.pointer,
    required this.local,
    required this.world,
  });

  final ScenePointerPhase phase;
  final int pointer;

  /// Position in logical pixels inside the surface.
  final Offset local;

  /// Position in engine world coordinates (origin at the centre, y down).
  final Offset world;
}

/// What a scene receives when it is entered.
class SceneContext {
  const SceneContext({
    required this.engine,
    required this.viewport,
    required this.pipImages,
    required this.sfx,
    required this.haptics,
    required this.reduceMotion,
  });

  final jge.Engine engine;

  /// Size of the surface in logical pixels.
  final Size viewport;

  final PipImageCache pipImages;
  final SfxService sfx;
  final HapticsService haptics;

  /// The user asked for reduced motion: skip shakes, flashes and long tweens.
  final bool reduceMotion;
}

/// One engine scene: a celebration, the grove, a mini game or a boss battle.
///
/// Only one scene runs at a time ([GameHost] enforces it). A scene builds its
/// renderables in [enter] and must be able to be entered again later.
///
/// World coordinates have their origin at the centre of the surface with y
/// pointing down. By default one world unit is one logical pixel; scenes
/// drawn on a fixed pixel grid can return a [worldSize] instead.
abstract class GameScene {
  /// Drawn over Flutter UI with a transparent background (celebrations).
  ///
  /// Every scene starts with a transparent engine background; an opaque
  /// scene either covers the surface with its own art or sets
  /// `ctx.engine.rendering.backgroundColor` in [enter].
  bool get transparent => false;

  /// The world size (in world units) the camera zooms to fit into the
  /// surface, for scenes built on a fixed pixel grid (e.g. `Size(180, 320)`).
  ///
  /// The zoom is chosen so one world unit covers a whole number of physical
  /// pixels, which keeps pixel art crisp (see [GameHost.pixelZoom]); the
  /// visible area is therefore at least [worldSize]. Null (the default)
  /// keeps one world unit per logical pixel.
  Size? get worldSize => null;

  /// Zoom [worldSize] to fill the surface exactly instead of rounding down
  /// to whole physical pixels: the art may be a touch uneven but lines up
  /// with the layout around it (the grove card is as wide as the page).
  bool get fillsSurface => false;

  /// Whether level-up and rank-up celebrations wait while this scene holds
  /// the engine, so they never interrupt a game, a breathing session or a
  /// boss battle. Defaults to true for opaque scenes.
  bool get defersCelebrations => !transparent;

  /// While true, [update] is not called (in-game pause; the engine keeps
  /// rendering).
  bool paused = false;

  Future<void> enter(SceneContext ctx);

  /// Called every fixed step (dt in seconds, capped) while not [paused].
  void update(double dt);

  void onPointer(ScenePointer pointer) {}

  void onResize(Size viewport) {}

  /// Removes everything the scene added.
  void exit();
}
