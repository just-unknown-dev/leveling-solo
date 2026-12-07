import 'package:flutter/painting.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;

import 'camera_shake.dart';
import 'scene_stage.dart';

/// Returns the shared engine to an empty state between scenes.
///
/// The engine has no single "clear scene" call, so this removes everything
/// a scene may have added: what it put on the [SceneStage] (renderables and
/// particle bursts), any other ECS entities and systems, post-process
/// passes, the camera's shake, zoom and effects, physics bodies and joints,
/// held input and time scaling.
abstract final class EngineReset {
  /// A fully transparent background (Flutter shows through).
  static const Color transparent = Color(0x00000000);

  static void clear(jge.Engine engine) {
    if (!engine.isInitialized) return;
    engine.stage.clear();
    engine.world
      ..destroyAllEntities()
      ..clearSystems();
    engine.rendering
      ..clear()
      ..backgroundColor = transparent;
    // The shake comes off the camera before the camera is reset.
    engine.cameraShake.reset();
    engine.camera.mainCamera.reset();
    // Copies: the native engine's lists are live views.
    final physics = engine.physics;
    for (final joint in List.of(physics.joints)) {
      physics.removeJoint(joint);
    }
    for (final body in List.of(physics.bodies)) {
      physics.removeBody(body);
    }
    engine.input.releaseHeld();
    engine.time.timeScale = 1;
  }
}
