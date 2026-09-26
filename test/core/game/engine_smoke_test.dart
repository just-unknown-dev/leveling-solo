import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;

/// Spike: the engine initialises, runs, renders a GameWidget and plays a
/// particle burst inside `flutter test` (native physics included).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(jge.Engine.resetInstance);

  test('engine initialises and steps', () async {
    final engine = jge.Engine();
    expect(await engine.initialize(), isTrue);
    engine.rendering.backgroundColor = const Color(0x00000000);

    final burst = jge.ParticleEffects.sparkle(position: jge.Vector3.zero())
      ..burst(20)
      ..isEmitting = false;
    engine.rendering.addManagedEmitter(burst);
    engine.start();
    for (var i = 0; i < 180; i++) {
      engine.systemManager.runUpdateCycle(1 / 60);
    }
    expect(burst.isComplete, isTrue);
    engine.stop();
  });

  testWidgets('GameWidget mounts once the engine is ready', (tester) async {
    final engine = jge.Engine();
    await tester.runAsync(engine.initialize);
    engine.start();
    await tester.pumpWidget(
      MaterialApp(
        home: ExcludeFocus(
          child: jge.GameWidget(engine: engine, showFPS: false),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(jge.GameWidget), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    engine.stop();
  });
}
