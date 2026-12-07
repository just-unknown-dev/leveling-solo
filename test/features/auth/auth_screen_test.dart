import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:leveling_solo/app/router/app_router.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/auth/auth_return.dart';
import 'package:leveling_solo/features/auth/auth_screen.dart';
import 'package:leveling_solo/features/settings/settings_screen.dart';
import 'package:leveling_solo/features/today/today_screen.dart';

import '../../support/app_harness.dart';
import '../profile/screen_test_utils.dart';

String location() =>
    GoRouter.of(rootNavigatorKey.currentContext!)
        .routerDelegate
        .currentConfiguration
        .uri
        .toString();

void main() {
  group('authReturnLocation', () {
    test('keeps in-app locations', () {
      expect(authReturnLocation('/habits'), '/habits');
      expect(authReturnLocation('/habits/abc?tab=2'), '/habits/abc?tab=2');
      expect(authReturnLocation(' /today '), '/today');
    });

    test('decodes a still-encoded location', () {
      expect(
        authReturnLocation('%2Fhabits%2Fabc%3Ftab%3D2'),
        '/habits/abc?tab=2',
      );
    });

    test('round-trips what the router puts in `from`', () {
      const original = '/quests/abc/edit?x=1&y=a b';
      final from = Uri.parse(Routes.authFrom(original)).queryParameters['from'];
      expect(authReturnLocation(from), original);
    });

    test('rejects empty, external and looping locations', () {
      for (final from in [
        null,
        '',
        '   ',
        'habits',
        'https://example.com/habits',
        '//example.com',
        r'/\example.com',
        '%2F%2Fexample.com',
        '%E0%A4%A',
        '/auth',
        '/auth?from=%2Fhabits',
        '/to\nday',
      ]) {
        expect(authReturnLocation(from), isNull, reason: '$from');
      }
    });
  });

  group('AuthScreen', () {
    setUp(() => AppHarness.create());
    tearDown(AppHarness.reset);

    for (final MapEntry(key: theme, value: mode) in themes.entries) {
      testWidgets('renders on a small phone ($theme)', (tester) async {
        useSmallPhone(tester);
        await pumpApp(tester, location: Routes.auth, themeMode: mode);

        expect(find.byType(AuthScreen), findsOneWidget);
        expect(find.text('Leveling Solo'), findsOneWidget);
        await expectAfterScrolling(tester, find.text('Continue as guest'));
        await scrollThrough(tester);
        expectTooltipsOnIconButtons(tester);
      });
    }

    testWidgets('continuing goes back to `from`', (tester) async {
      await pumpApp(tester, location: Routes.authFrom(Routes.settings));
      expect(find.byType(AuthScreen), findsOneWidget);

      await tapAfterScrolling(tester, find.text('Continue as guest'));

      expect(location(), Routes.settings);
      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('an external `from` is ignored', (tester) async {
      await pumpApp(
        tester,
        location: Routes.authFrom('https://example.com/phish'),
      );

      await tapAfterScrolling(tester, find.text('Continue as guest'));

      expect(location(), Routes.today);
      expect(find.byType(TodayScreen), findsOneWidget);
    });

    testWidgets('without `from` a pushed sign-in page closes', (tester) async {
      await pumpApp(tester, location: Routes.settings);
      GoRouter.of(tester.element(find.byType(SettingsScreen)))
          .push<void>(Routes.auth)
          .ignore();
      await settle(tester);
      expect(find.byType(AuthScreen), findsOneWidget);

      await tapAfterScrolling(tester, find.text('Continue as guest'));

      expect(find.byType(AuthScreen), findsNothing);
      expect(location(), Routes.settings);
    });
  });
}
