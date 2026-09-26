import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/router/routes.dart';

import '../../support/app_harness.dart';
import 'habit_fixtures.dart';

/// Tap targets (44 px), labels and text contrast on the Habits pages.
void main() {
  setUp(() async {
    app = await AppHarness.create(onboardingDone: true);
    await seedHabits();
  });
  tearDown(AppHarness.reset);

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    final theme = mode == ThemeMode.dark ? 'Night' : 'Day';
    final pages = <String, String Function()>{
      'list': () => Routes.habits,
      'detail': () => Routes.habit(seeded['Read 10 pages']!.uid),
      'editor': () => Routes.habitEdit(seeded['Journal']!.uid),
    };
    for (final MapEntry(key: name, value: location) in pages.entries) {
      testWidgets('the $name page meets the guidelines ($theme)', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpApp(tester, location: location(), themeMode: mode);

        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }
  }
}
