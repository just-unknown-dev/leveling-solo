import 'package:just_game_engine/just_game_engine.dart' as jge;

/// What the scenes draw on an engine: renderables and particle bursts, each
/// kept on an entity of the engine's world.
///
/// just_game_engine 2 draws only through its ECS (a `RenderableComponent`
/// or a `ParticleEmitterComponent` on an entity, drawn by the world's
/// `RenderSystem`). The stage keeps the scenes' add-and-remove style on top
/// of that:
///
/// * a renderable keeps its own position, rotation and scale: its entity's
///   transform is not copied into it, so scenes move it as before;
/// * a burst's emitter keeps its own position too, is updated by the
///   world's `ParticleSystem`, and its entity goes once its last particle
///   has faded;
/// * the stage adds the two systems, and hooks the world into the engine's
///   drawing, the first time something is added, so it works on any
///   initialised engine (a bare one in a test too).
///
/// Draw order is the renderable's own `layer`, then `zOrder`, then the
/// order things were added. Get an engine's stage with `engine.stage`.
class SceneStage {
  SceneStage._(this._engine);

  static final Expando<SceneStage> _stages = Expando<SceneStage>('SceneStage');

  /// The stage of [engine] (one per engine).
  static SceneStage of(jge.Engine engine) =>
      _stages[engine] ??= SceneStage._(engine);

  final jge.Engine _engine;
  final Map<jge.Renderable, jge.Entity> _entities = Map.identity();

  /// Draws [renderable] until it is [remove]d. Adding it again does nothing.
  void add(jge.Renderable renderable) {
    if (contains(renderable)) return;
    final world = _wire();
    _entities[renderable] = world.createEntityWithComponents([
      jge.TransformComponent(),
      jge.RenderableComponent(renderable: renderable, syncTransform: false),
    ]);
  }

  /// Updates and draws [emitter] until it is complete (no more emission and
  /// no live particles), or until it is [remove]d.
  ///
  /// The emitter is disposed when it leaves the stage: emit a new one for
  /// each burst.
  void emit(jge.ParticleEmitter emitter) {
    if (contains(emitter)) return;
    final world = _wire();
    _entities[emitter] = world.createEntityWithComponents([
      jge.TransformComponent(),
      jge.ParticleEmitterComponent(
        emitter: emitter,
        syncPositionFromTransform: false,
        removeEntityWhenComplete: true,
      ),
    ]);
  }

  /// Stops drawing [renderable] (a renderable or an emitter).
  void remove(jge.Renderable renderable) {
    final entity = _entities.remove(renderable);
    if (entity == null || !_engine.isInitialized) return;
    final world = _engine.world;
    if (world.isEntityAlive(entity)) world.destroyEntity(entity);
  }

  /// Whether [renderable] is on the stage (a finished burst no longer is).
  bool contains(jge.Renderable renderable) {
    final entity = _entities[renderable];
    if (entity == null) return false;
    if (_engine.isInitialized && _engine.world.isEntityAlive(entity)) {
      return true;
    }
    _entities.remove(renderable);
    return false;
  }

  /// Everything on the stage, renderables and emitters, oldest first.
  List<jge.Renderable> get renderables {
    _prune();
    return List.unmodifiable(_entities.keys);
  }

  /// How many things are on the stage.
  int get count {
    _prune();
    return _entities.length;
  }

  /// Removes everything from the stage.
  void clear() {
    if (_engine.isInitialized) {
      final world = _engine.world;
      for (final entity in _entities.values) {
        if (world.isEntityAlive(entity)) world.destroyEntity(entity);
      }
    }
    _entities.clear();
  }

  void _prune() {
    if (!_engine.isInitialized) {
      _entities.clear();
      return;
    }
    final world = _engine.world;
    _entities.removeWhere((_, entity) => !world.isEntityAlive(entity));
  }

  /// Makes sure the world draws and updates what the stage puts in it.
  jge.World _wire() {
    final engine = _engine;
    final world = engine.world;
    if (!world.hasSystem<jge.RenderSystem>()) {
      world.addSystem(
        jge.RenderSystem(
          camera: engine.camera.mainCamera,
          statsSink: engine.rendering,
          clock: () => engine.time.totalTime,
        ),
      );
    }
    if (!world.hasSystem<jge.ParticleSystem>()) {
      world.addSystem(jge.ParticleSystem());
    }
    // GameWidget adds the same hook when it mounts; adding it here as well
    // draws the world when the engine renders without one (tests).
    engine.rendering.overlayHooks.addIfAbsent(world.render);
    return world;
  }
}

/// `engine.stage`: the engine's [SceneStage].
extension SceneStageOfEngine on jge.Engine {
  SceneStage get stage => SceneStage.of(this);
}
