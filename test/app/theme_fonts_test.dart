import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/theme/app_theme.dart';
import 'package:leveling_solo/app/theme/app_typography.dart';
import 'package:leveling_solo/l10n/l10n.dart';
import 'package:leveling_solo/shared/widgets/app_choice_chip.dart';
import 'package:leveling_solo/shared/widgets/hud_label.dart';

/// The font family [text] is actually painted with.
String? fontOf(WidgetTester tester, String text) {
  final paragraph = find.descendant(
    of: find.text(text).first,
    matching: find.byType(RichText),
    matchRoot: true,
  );
  return tester.widget<RichText>(paragraph.first).text.style?.fontFamily;
}

void main() {
  for (final (name, theme) in [
    ('Night', AppTheme.night()),
    ('Day', AppTheme.day()),
  ]) {
    group('$name theme fonts', () {
      testWidgets('components render in DM Sans, never Roboto', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            localizationsDelegates: L10n.delegates,
            supportedLocales: L10n.supportedLocales,
            home: Scaffold(
              appBar: AppBar(title: const Text('Bar title')),
              body: Builder(
                builder: (context) => ListView(
                  children: [
                    FilledButton(onPressed: () {}, child: const Text('Filled')),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text('Outlined'),
                    ),
                    TextButton(onPressed: () {}, child: const Text('Plain')),
                    ChoiceChip(
                      label: const Text('Chip on'),
                      selected: true,
                      onSelected: (_) {},
                    ),
                    ChoiceChip(
                      label: const Text('Chip off'),
                      selected: false,
                      onSelected: (_) {},
                    ),
                    AppChoiceChip(
                      label: 'App chip',
                      selected: true,
                      onSelected: () {},
                    ),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 0, label: Text('Seg A')),
                        ButtonSegment(value: 1, label: Text('Seg B')),
                      ],
                      selected: const {0},
                      onSelectionChanged: (_) {},
                    ),
                    const TextField(
                      decoration: InputDecoration(labelText: 'Field label'),
                    ),
                    const HudLabel('Daily quests'),
                    TextButton(
                      onPressed: () => ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(const SnackBar(content: Text('Snack'))),
                      child: const Text('Show snack'),
                    ),
                    TextButton(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) => const AlertDialog(
                          title: Text('Dialog title'),
                          content: Text('Dialog body'),
                        ),
                      ),
                      child: const Text('Show dialog'),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: NavigationBar(
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.home), label: 'Nav A'),
                  NavigationDestination(icon: Icon(Icons.flag), label: 'Nav B'),
                ],
              ),
            ),
          ),
        );

        const sans = AppTypography.sans;
        for (final text in [
          'Bar title',
          'Filled',
          'Outlined',
          'Plain',
          'Chip on',
          'Chip off',
          'App chip',
          'Seg A',
          'Seg B',
          'Field label',
          'Nav A',
          'Nav B',
        ]) {
          expect(fontOf(tester, text), sans, reason: text);
        }
        expect(fontOf(tester, 'DAILY QUESTS'), AppTypography.display);

        await tester.ensureVisible(find.text('Show snack'));
        await tester.tap(find.text('Show snack'));
        await tester.pumpAndSettle();
        expect(fontOf(tester, 'Snack'), sans);

        ScaffoldMessenger.of(
          tester.element(find.text('Show dialog')),
        ).hideCurrentSnackBar();
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Show dialog'));
        await tester.tap(find.text('Show dialog'));
        await tester.pumpAndSettle();
        expect(fontOf(tester, 'Dialog title'), sans);
        expect(fontOf(tester, 'Dialog body'), sans);
      });

      test('text theme: DM Sans for reading, Space Grotesk for display', () {
        final text = theme.textTheme;
        for (final style in [
          text.headlineLarge,
          text.headlineSmall,
          text.titleLarge,
          text.titleMedium,
          text.bodyLarge,
          text.bodyMedium,
          text.bodySmall,
          text.labelLarge,
          text.labelSmall,
        ]) {
          expect(style?.fontFamily, AppTypography.sans);
        }
        for (final style in [
          text.displayLarge,
          text.displayMedium,
          text.displaySmall,
        ]) {
          expect(style?.fontFamily, AppTypography.display);
          expect(style?.fontWeight, FontWeight.w600);
        }
        final hud = theme.extension<AppTextStyles>()!;
        expect(hud.hud.fontFamily, AppTypography.display);
        expect(hud.stat.fontFamily, AppTypography.display);
        expect(hud.statLarge.fontSize, 34);
      });
    });
  }
}
