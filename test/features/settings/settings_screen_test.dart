import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/app/theme/app_theme.dart';
import 'package:leveling_solo/core/settings/app_settings.dart';
import 'package:leveling_solo/features/pip/ui/character_portrait.dart';
import 'package:leveling_solo/features/settings/settings_screen.dart';
import 'package:leveling_solo/l10n/l10n.dart';

import '../../support/app_harness.dart';
import '../profile/screen_test_utils.dart';

void main() {
  late AppHarness app;

  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  /// The settings as stored (a fresh read of the key-value store).
  Future<AppSettings> stored(WidgetTester tester) async {
    final fresh = AppSettings(app.core.kv);
    await tester.runAsync(fresh.load);
    return fresh;
  }

  SwitchListTile switchTile(WidgetTester tester, String key) =>
      tester.widget<SwitchListTile>(find.byKey(ValueKey(key)));

  for (final MapEntry(key: theme, value: mode) in themes.entries) {
    testWidgets('settings render on a small phone ($theme)', (tester) async {
      useSmallPhone(tester);
      await pumpApp(tester, location: Routes.settings, themeMode: mode);

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.text('APPEARANCE'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Night'), findsOneWidget);
      expect(find.text('Day'), findsOneWidget);
      await expectAfterScrolling(tester, find.text('Sound effects'));
      await expectAfterScrolling(tester, find.text('Show Pip'));
      expect(find.byType(CharacterPortrait), findsOneWidget);
      await expectAfterScrolling(tester, find.text('Account & sync'));
      await scrollThrough(tester);
      expectTooltipsOnIconButtons(tester);
    });
  }

  testWidgets('toggles are stored through AppSettings', (tester) async {
    await pumpApp(tester, location: Routes.settings);
    final settings = app.settings;
    expect(settings.sound.value, isFalse, reason: 'sound is off by default');
    expect(switchTile(tester, 'settings.sound').value, isFalse);

    await tapAfterScrolling(
      tester,
      find.byKey(const ValueKey('settings.sound')),
    );
    await tapAfterScrolling(
      tester,
      find.byKey(const ValueKey('settings.haptics')),
    );
    await tapAfterScrolling(
      tester,
      find.byKey(const ValueKey('settings.companion')),
    );

    expect(settings.sound.value, isTrue);
    expect(settings.haptics.value, isFalse);
    expect(settings.companion.value, isFalse);
    expect(switchTile(tester, 'settings.sound').value, isTrue);
    expect(switchTile(tester, 'settings.companion').value, isFalse);

    final saved = await stored(tester);
    expect(saved.sound.value, isTrue);
    expect(saved.haptics.value, isFalse);
    expect(saved.companion.value, isFalse);
  });

  testWidgets('the theme picker switches Night and Day', (tester) async {
    await pumpApp(tester, location: Routes.settings);
    final settings = app.settings;

    await tester.tap(find.text('Day'));
    await settle(tester);
    expect(settings.themeMode.value, AppThemeMode.day);
    expect(
      Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
      Brightness.light,
    );

    await tester.tap(find.text('System'));
    await settle(tester);
    expect(settings.themeMode.value, AppThemeMode.system);
    expect((await stored(tester)).themeMode.value, AppThemeMode.system);
  });

  testWidgets("Pip's name is saved on submit", (tester) async {
    await pumpApp(tester, location: Routes.settings);
    final field = find.byKey(const ValueKey('settings.pipName'));

    await tester.ensureVisible(field);
    await settle(tester);
    await tester.enterText(field, '  Mochi ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);

    expect(app.settings.pipName.value, 'Mochi');
    expect(find.text('Mochi it is.'), findsOneWidget);
    expect(find.text('Show Mochi'), findsOneWidget);
    expect((await stored(tester)).pipName.value, 'Mochi');

    // A blank name goes back to the default.
    await tester.enterText(field, '');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(app.settings.pipName.value, AppSettings.defaultPipName);
    await finish(tester);
  });

  testWidgets('sound is disabled with a note where it is unsupported', (
    tester,
  ) async {
    useSmallPhone(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.night(),
        localizationsDelegates: L10n.delegates,
        supportedLocales: L10n.supportedLocales,
        home: const SettingsScreen(soundSupported: false),
      ),
    );
    await settle(tester);

    await expectAfterScrolling(
      tester,
      find.text("Sound isn't available on the web yet"),
    );
    final sound = switchTile(tester, 'settings.sound');
    expect(sound.onChanged, isNull);
    expect(sound.value, isFalse);
    expect(switchTile(tester, 'settings.haptics').onChanged, isNotNull);
  });
}
