import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/theme/app_theme.dart';
import 'package:leveling_solo/features/pip/art/pip_image_cache.dart';
import 'package:leveling_solo/features/pip/ui/pip_avatar.dart';
import 'package:leveling_solo/features/pip/ui/pip_mood.dart';
import 'package:leveling_solo/features/pip/ui/pip_notice.dart';
import 'package:leveling_solo/l10n/l10n.dart';

import '../../support/app_harness.dart';

void main() {
  late AppHarness app;

  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  Widget host(Widget child, {ThemeMode mode = ThemeMode.dark}) => MaterialApp(
    theme: AppTheme.day(),
    darkTheme: AppTheme.night(),
    themeMode: mode,
    localizationsDelegates: L10n.delegates,
    supportedLocales: L10n.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('Pip is labelled for screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        const PipAvatar(level: 12, expression: PipExpression.happy, size: 96),
      ),
    );
    expect(find.bySemanticsLabel('Pip, happy, Bud form'), findsOneWidget);
    expect(tester.getSize(find.byType(PipAvatar)), const Size.square(96));
    semantics.dispose();
  });

  testWidgets('PipAvatar.me follows the level', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(host(const PipAvatar.me(size: 64)));
    expect(find.bySemanticsLabel('Pip, calm, Sprout form'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the image cache builds each sprite once', (tester) async {
    final cache = PipImageCache();
    const key = PipSpriteKey(level: 60, expression: PipExpression.cheer);
    final image = await tester.runAsync(() async {
      final pending = [cache.image(key), cache.image(key)];
      final images = await Future.wait(pending);
      expect(identical(images[0], images[1]), isTrue);
      return images.first;
    });
    expect(image!.width, 16);
    expect(image.height, 16);
    expect(cache.cached(key), same(image));
    expect(cache.cached(const PipSpriteKey(level: 2)), isNull);
  });

  testWidgets('the notice hides when the companion is off', (tester) async {
    await tester.pumpWidget(host(const PipNotice(message: 'Hello there')));
    expect(find.text('Hello there'), findsOneWidget);

    await tester.runAsync(() => app.settings.setCompanion(false));
    await tester.pump();
    expect(find.text('Hello there'), findsNothing);
  });

  testWidgets('a cheer lasts about a second', (tester) async {
    final mood = PipMood();
    addTearDown(mood.dispose);
    expect(mood.resolve(PipExpression.happy), PipExpression.happy);
    mood.cheer();
    expect(mood.resolve(PipExpression.happy), PipExpression.cheer);
    await tester.pump(const Duration(milliseconds: 900));
    expect(mood.value, PipExpression.cheer);
    await tester.pump(const Duration(milliseconds: 200));
    expect(mood.resolve(PipExpression.happy), PipExpression.happy);
  });
}
