import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/bootstrap/app_bootstrapper.dart';

void main() {
  // A Navigator would report "/" on the web and overwrite the URL the app
  // was opened with before the router exists (breaking deep links).
  testWidgets('the loading screen has no Navigator', (tester) async {
    await tester.pumpWidget(const StartupShell.loading());
    await tester.pump();

    expect(find.byType(Navigator), findsNothing);
    expect(find.text('Leveling Solo'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('the start-up error screen has no Navigator', (tester) async {
    await tester.pumpWidget(const StartupShell.failed(error: 'disk full'));
    await tester.pump();

    expect(find.byType(Navigator), findsNothing);
    expect(find.text('disk full'), findsOneWidget);
  });
}
