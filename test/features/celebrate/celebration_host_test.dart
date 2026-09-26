import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/theme/app_theme.dart';
import 'package:leveling_solo/core/game/game_host.dart';
import 'package:leveling_solo/features/celebrate/scene/celebration_scene.dart';
import 'package:leveling_solo/features/celebrate/state/celebration_coordinator.dart';
import 'package:leveling_solo/features/celebrate/ui/celebration_host.dart';
import 'package:leveling_solo/features/celebrate/ui/level_up_sheet.dart';
import 'package:leveling_solo/features/celebrate/ui/rank_up_overlay.dart';
import 'package:leveling_solo/features/pip/art/pip_image_cache.dart';
import 'package:leveling_solo/l10n/l10n.dart';

import '../../support/harness.dart';

void main() {
  late Harness h;
  late CelebrationCoordinator coordinator;
  final navigator = GlobalKey<NavigatorState>();
  final announcements = <String>[];

  setUp(() async {
    jge.Engine.resetInstance();
    h = await Harness.create();
    coordinator = CelebrationCoordinator(
      xp: h.xp,
      kv: h.kv,
      ownerUid: h.ownerUid,
      debounce: Duration.zero,
      adoptWindow: Duration.zero,
    )..start();
    await coordinator.ready;
    announcements.clear();
  });
  tearDown(() => coordinator.dispose());

  Future<void> pumpHost(WidgetTester tester, {GameHost? host}) async {
    // A phone-sized screen.
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        final data = (message! as Map<Object?, Object?>)['data'];
        if (data case {'message': final String text}) announcements.add(text);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.night(),
        navigatorKey: navigator,
        localizationsDelegates: L10n.delegates,
        supportedLocales: L10n.supportedLocales,
        builder: (context, child) => CelebrationHost(
          coordinator: coordinator,
          navigatorKey: navigator,
          host: host ?? GameHost(enabled: false),
          child: child!,
        ),
        home: const Scaffold(body: Text('home')),
      ),
    );
    await tester.pump();
  }

  testWidgets('a level-up opens the sheet until Nice', (tester) async {
    await pumpHost(tester);
    coordinator.pending.value = const LevelUpMoment(fromLevel: 12, toLevel: 13);
    await tester.pumpAndSettle();

    expect(find.byType(LevelUpSheet), findsOneWidget);
    expect(find.text('LEVEL UP'), findsOneWidget);
    expect(find.text('13'), findsOneWidget);
    expect(find.text('Lv 12'), findsOneWidget);
    expect(find.text('+ Spark'), findsOneWidget);
    expect(find.text('Pip found a spark'), findsOneWidget);
    expect(
      find.text(
        'One new growth mark per level. '
        '7 more levels until Pip blooms at B-rank.',
      ),
      findsOneWidget,
    );
    expect(find.text('0 / 1,300 XP'), findsOneWidget);
    expect(find.text('to level 14'), findsOneWidget);
    expect(announcements, ['Level up! You reached level 13.']);

    await tester.tap(find.text('Nice'));
    await tester.pumpAndSettle();
    expect(find.byType(LevelUpSheet), findsNothing);
    expect(coordinator.pending.value, isNull);
  });

  testWidgets('a rank-up shows the rank card until Continue', (tester) async {
    await pumpHost(tester);
    coordinator.pending.value = const RankUpMoment(fromLevel: 19, toLevel: 20);
    await tester.pumpAndSettle();

    expect(find.byType(RankUpOverlay), findsOneWidget);
    // No engine here: the card shows at once, without Skip.
    expect(find.text('Skip'), findsNothing);
    expect(find.text('SYSTEM NOTICE'), findsOneWidget);
    expect(find.text('RANK UP'), findsOneWidget);
    expect(find.text('B-rank · Veteran'), findsOneWidget);
    expect(find.text('Pip grew a bloom'), findsOneWidget);
    expect(find.text('19,000'), findsOneWidget);
    expect(find.text('A-rank at level 30'), findsOneWidget);
    expect(announcements, ['Rank up! You are now B-rank · Veteran.']);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(RankUpOverlay), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(coordinator.pending.value, isNull);
  });

  testWidgets('the next moment follows once the first is closed', (
    tester,
  ) async {
    await pumpHost(tester);
    coordinator.pending.value = const LevelUpMoment(fromLevel: 1, toLevel: 2);
    await tester.pumpAndSettle();
    expect(find.text('Lv 1'), findsOneWidget);

    // Back closes the sheet like Nice.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LevelUpSheet), findsNothing);
    expect(coordinator.pending.value, isNull);

    coordinator.pending.value = const RankUpMoment(fromLevel: 44, toLevel: 45);
    await tester.pumpAndSettle();
    expect(find.text('S-rank · Sovereign'), findsOneWidget);
    expect(find.text('Top rank reached'), findsOneWidget);
    expect(find.text('Pip grew a crown'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
  });

  testWidgets('with the engine, the cutscene plays until Skip', (tester) async {
    final host = GameHost(pipImages: PipImageCache());
    await tester.runAsync(() async {
      await host.warmUp();
      await host.pipImages.precache(const [
        PipSpriteKey(level: 19),
        PipSpriteKey(level: 19, expression: PipExpression.happy),
        PipSpriteKey(level: 20, expression: PipExpression.cheer),
      ]);
    });
    await pumpHost(tester, host: host);
    coordinator.pending.value = const RankUpMoment(fromLevel: 19, toLevel: 20);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(jge.GameWidget), findsOneWidget);
    final scene = host.activeScene.value;
    expect(scene, isA<CelebrationScene>());
    expect((scene! as CelebrationScene).beat.value, CelebrationBeat.gather);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Skip'), findsNothing);
    expect((scene as CelebrationScene).isComplete, isTrue);

    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(RankUpOverlay), findsNothing);
    expect(host.activeScene.value, isNull);
    expect(coordinator.pending.value, isNull);
  });

  testWidgets('with the engine, the level-up Pip pops in the sheet', (
    tester,
  ) async {
    final host = GameHost(pipImages: PipImageCache());
    await tester.runAsync(() async {
      await host.warmUp();
      await host.pipImages.precache(const [
        PipSpriteKey(level: 5, expression: PipExpression.happy),
        PipSpriteKey(level: 6, expression: PipExpression.happy),
      ]);
    });
    await pumpHost(tester, host: host);
    coordinator.pending.value = const LevelUpMoment(fromLevel: 5, toLevel: 6);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(jge.GameWidget), findsOneWidget);
    expect(host.activeScene.value, isA<CelebrationScene>());

    await tester.tap(find.text('Nice'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(LevelUpSheet), findsNothing);
    expect(host.activeScene.value, isNull);
  });
}
