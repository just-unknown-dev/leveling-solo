import 'package:flutter/painting.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;

/// Returns the shared engine to an empty state between scenes.
///
/// The engine has no single "clear scene" call, so this removes everything
/// a scene may have added: managed particle emitters, renderables and
/// post-process passes, tweens, ECS entities and systems, parallax layers,
/// camera behaviours, zoom, shake and effects, physics bodies and joints,
/// input state and time scaling.
abstract final class EngineReset {
  /// A fully transparent background (Flutter shows through).
  static const Color transparent = Color(0x00000000);

  static void clear(jge.Engine engine) {
    if (!engine.isInitialized) return;
    final rendering = engine.rendering;
    // Managed emitters are also renderables; removing them through the
    // rendering engine stops their automatic updates as well.
    for (final emitter
        in rendering.renderables.whereType<jge.ParticleEmitter>()) {
      rendering.removeManagedEmitter(emitter);
    }
    rendering
      ..clear()
      ..backgroundColor = transparent;
    engine.animation.clear();
    engine.world
      ..destroyAllEntities()
      ..clearSystems();
    engine.parallax.clear();
    engine.cameraSystem.clearBehaviors();
    rendering.camera.reset();
    final physics = engine.physics;
    for (final joint in physics.joints) {
      physics.removeJoint(joint);
    }
    for (final body in physics.bodies) {
      physics.removeBody(body);
    }
    engine.input.clear();
    engine.time.timeScale = 1;
  }
}
