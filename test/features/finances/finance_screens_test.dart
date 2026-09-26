import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/app/theme/app_tokens.dart';
import 'package:leveling_solo/features/finances/domain/finance_framework.dart';
import 'package:leveling_solo/features/finances/state/finances_controller.dart';
import 'package:leveling_solo/features/finances/ui/finance_onboarding_screen.dart';
import 'package:leveling_solo/features/finances/ui/finance_settings_screen.dart';
import 'package:leveling_solo/features/finances/ui/finances_screen.dart';
import 'package:leveling_solo/features/finances/ui/transaction_editor_screen.dart';
import 'package:leveling_solo/features/finances/ui/widgets/finance_baseline_card.dart';
import 'package:leveling_solo/shared/widgets/game_tile.dart';
import 'package:leveling_solo/shared/widgets/xp_bar.dart';

import '../../support/app_harness.dart';

late AppHarness app;

FinancesController get finances => app.core.finances;

Money inr(num amount) => Money.fromMajor(amount.toDouble(), 'INR');

/// A month with income, spending near and over caps, tags, savings, a
/// backdated entry and one very large amount (Friday 25 September 2026).
Future<void> seedMoney() async {
  final today = app.core.clock.today();
  await finances.addTransaction(
    category: FinanceCategory.salary,
    amount: inr(52000),
    note: 'September salary',
  );
  await finances.addTransaction(
    category: FinanceCategory.food,
    amount: inr(5400),
    subcategory: 'Groceries',
    tags: ['Groceries', 'Weekly shop'],
  );
  await finances.addTransaction(
    category: FinanceCategory.housing,
    amount: inr(9000),
    note: 'Rent',
    tags: ['Rent'],
  );
  await finances.addTransaction(
    category: FinanceCategory.shopping,
    amount: inr(1234567.89),
    note: 'A very long note that has to fit on a small phone somehow',
    tags: ['Gadgets', 'A rather long custom tag'],
  );
  await finances.addTransaction(
    category: FinanceCategory.savings,
    amount: inr(10000),
  );
  await finances.addTransaction(
    category: FinanceCategory.transport,
    amount: inr(300),
    date: today.addDays(-3),
  );
  await app.core.settle();
}

/// A small phone with large text.
void useSmallPhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(360, 640)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Scrolls the page to its end, so every part of it gets built and laid out
/// (where overflows show up), checking icon buttons on the way.
Future<void> scrollThrough(WidgetTester tester) async {
  for (var i = 0; i < 14; i++) {
    final lists = find.byType(Scrollable);
    if (lists.evaluate().isEmpty) return;
    expectTooltipsOnIconButtons(tester);
    await tester.drag(lists.first, const Offset(0, -300));
    await settle(tester);
  }
  expectTooltipsOnIconButtons(tester);
}

void expectTooltipsOnIconButtons(WidgetTester tester) {
  for (final button in tester.widgetList<IconButton>(find.byType(IconButton))) {
    expect(button.tooltip, isNotNull, reason: '${button.icon}');
  }
}

/// Scrolls the page down until [finder] exists (lists build lazily), then
/// into view.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 20 && finder.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await settle(tester);
  }
  await tester.ensureVisible(finder.first);
  await settle(tester);
}

/// Taps [finder] and lets the database work behind it finish.
///
/// The tap itself stays in the test's zone, so animations it starts (a snack
/// bar hiding, a page popping) finish within the test.
Future<void> tapAndWait(WidgetTester tester, Finder finder) async {
  await scrollTo(tester, finder);
  await tester.tap(finder.first);
  await settle(tester);
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  await settle(tester);
}

/// Lets snack bars time out so no timer outlives the test.
Future<void> finish(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await settle(tester);
}

void main() {
  setUp(() async {
    app = await AppHarness.create();
    await seedMoney();
  });
  tearDown(AppHarness.reset);

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    final theme = mode == ThemeMode.dark ? 'Night' : 'Day';

    testWidgets('Money renders on a small phone ($theme)', (tester) async {
      useSmallPhone(tester);
      await pumpApp(tester, location: Routes.finances, themeMode: mode);

      expect(find.byType(FinancesScreen), findsOneWidget);
      // The baseline is offered, never opened on its own.
      expect(find.byType(FinanceOnboardingScreen), findsNothing);
      expect(find.text('Set your baseline'), findsOneWidget);
      expect(find.text('NOT SPENT'), findsOneWidget);
      expect(find.text('SEPTEMBER 2026'), findsOneWidget);
      for (final icon in [
        Icons.chevron_left_rounded,
        Icons.chevron_right_rounded,
      ]) {
        final size = tester.getSize(find.widgetWithIcon(IconButton, icon));
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
      }

      await scrollThrough(tester);
      expect(find.text('TRANSACTIONS'), findsOneWidget);
      expect(find.byIcon(Icons.lock_rounded), findsNothing);
      expect(find.byTooltip('Delete'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the editor renders on a small phone ($theme)', (tester) async {
      useSmallPhone(tester);
      await pumpApp(
        tester,
        location: Routes.transactionNew(kind: 'expense'),
        themeMode: mode,
      );

      expect(find.byType(TransactionEditorScreen), findsOneWidget);
      expect(find.text('Amount'), findsOneWidget);
      expect(find.byIcon(Icons.lock_rounded), findsNothing);
      expectTooltipsOnIconButtons(tester);

      await scrollTo(tester, find.text('Tags & note'));
      await tester.tap(find.text('Tags & note'));
      await settle(tester);
      expect(find.text('Note (optional)'), findsOneWidget);

      await scrollThrough(tester);
      final save = find.widgetWithText(FilledButton, 'Add expense');
      expect(save, findsOneWidget);
      expect(
        tester.widget<FilledButton>(save).style?.backgroundColor,
        isNull,
        reason: 'the save button uses the neutral primary (mana)',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('settings render on a small phone ($theme)', (tester) async {
      useSmallPhone(tester);
      await pumpApp(tester, location: Routes.financeSettings, themeMode: mode);

      expect(find.byType(FinanceSettingsScreen), findsOneWidget);
      await scrollThrough(tester);
      expect(find.text('Save'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the baseline page renders on a small phone ($theme)', (
      tester,
    ) async {
      useSmallPhone(tester);
      await pumpApp(
        tester,
        location: Routes.financeOnboarding,
        themeMode: mode,
      );

      expect(find.byType(FinanceOnboardingScreen), findsOneWidget);
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(
        find.text(
          'Your numbers stay on your device and in your private backup.',
        ),
        findsOneWidget,
      );

      await scrollTo(tester, find.byType(TextFormField));
      await tester.enterText(find.byType(TextFormField).first, '50000');
      await settle(tester);
      await scrollThrough(tester);
      expect(
        find.textContaining('Starting targets: spend up to ₹20,000'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Money uses the character-card look', (tester) async {
    await pumpApp(tester, location: Routes.finances);
    final t = AppTokens.night;

    // The money level as a HUD label in the money colour.
    final hud = find.text('MONEY PATH · LEVEL 1');
    expect(hud, findsOneWidget);
    expect(tester.widget<Text>(hud).style?.color, t.areaMoney);
    final settings = tester.getSize(find.byTooltip('Budget & currency'));
    expect(settings.width, greaterThanOrEqualTo(44));
    expect(settings.height, greaterThanOrEqualTo(44));

    // The baseline is an invite: a dashed tile in the money colour.
    final invite = tester.widget<GameTile>(
      find.descendant(
        of: find.byType(FinanceBaselineCard),
        matching: find.byType(GameTile),
      ),
    );
    expect(invite.state, GameTileState.invite);
    expect(invite.accent, t.areaMoney);

    // Spending is far over budget: a 10-segment bar in danger.
    final budget = tester.widget<XpBar>(
      find.byWidgetPredicate(
        (w) => w is XpBar && w.semanticsLabel == 'Spending budget',
      ),
    );
    expect(budget.segments, 10);
    expect(budget.color, t.danger);

    // Alerts are lifted tiles: reward gold near a cap, danger over one.
    await scrollTo(tester, find.textContaining('is over its cap'));
    GameTile alertTile(String text) => tester.widget<GameTile>(
      find.ancestor(
        of: find.textContaining(text).first,
        matching: find.byType(GameTile),
      ),
    );
    expect(alertTile('is over its cap').state, GameTileState.active);
    expect(alertTile('is over its cap').accent, t.danger);
    expect(alertTile('is close to its cap').accent, t.reward);

    // Transactions are tiles led by their category's icon tile.
    final salary = find.text('September salary');
    await scrollTo(tester, salary);
    final icon = tester.widget<AreaIconTile>(
      find.descendant(
        of: find.ancestor(of: salary, matching: find.byType(GameTile)),
        matching: find.byType(AreaIconTile),
      ),
    );
    expect(icon.icon, FinanceCategory.salary.icon);
    expect(icon.color, FinanceCategory.salary.colorIn(t));
  });

  testWidgets('with nothing logged, an invite tile opens the editor', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final t in [...finances.recentTransactions.value]) {
        await finances.deleteTransaction(t);
      }
      await app.core.settle();
    });
    await pumpApp(tester, location: Routes.finances);

    final invite = find.widgetWithText(
      FinanceInviteTile,
      'No transactions logged yet.',
    );
    await scrollTo(tester, invite);
    await tester.tap(invite);
    await settle(tester);
    expect(find.byType(TransactionEditorScreen), findsOneWidget);
  });

  testWidgets('the baseline card opens the page; Back returns', (tester) async {
    await pumpApp(tester, location: Routes.finances);

    await scrollTo(tester, find.text('Set baseline'));
    await tester.tap(find.text('Set baseline'));
    await settle(tester);
    expect(find.byType(FinanceOnboardingScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.byType(FinancesScreen), findsOneWidget);
    expect(find.byType(FinanceOnboardingScreen), findsNothing);
    expect(finances.onboardingDone.value, isFalse);
  });

  testWidgets('skipping the baseline hides the card', (tester) async {
    await pumpApp(tester, location: Routes.finances);
    await scrollTo(tester, find.text('Set baseline'));
    await tester.tap(find.text('Set baseline'));
    await settle(tester);

    await tapAndWait(tester, find.text('Skip for now (start at level 1)'));
    expect(finances.onboardingDone.value, isTrue);
    expect(find.byType(FinancesScreen), findsOneWidget);
    expect(find.text('Set your baseline'), findsNothing);
  });

  testWidgets('logging from the editor saves the amount on the chosen day', (
    tester,
  ) async {
    await pumpApp(tester, location: Routes.finances);
    final xp = app.core.totalXp;

    await scrollTo(tester, find.widgetWithText(FilledButton, 'Add expense'));
    await tester.tap(find.widgetWithText(FilledButton, 'Add expense'));
    await settle(tester);
    expect(find.byType(TransactionEditorScreen), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '250');
    await scrollTo(tester, find.text('Yesterday'));
    await tester.tap(find.text('Yesterday'));
    await settle(tester);
    await tapAndWait(tester, find.widgetWithText(FilledButton, 'Add expense'));

    expect(find.byType(FinancesScreen), findsOneWidget);
    final logged = finances.recentTransactions.value.firstWhere(
      (t) => t.amount == inr(250),
    );
    expect(logged.category, FinanceCategory.food);
    expect(logged.date, app.core.clock.today().addDays(-1));
    expect(app.core.totalXp, xp + 5);
  });

  testWidgets('deleting a transaction offers Undo instead of a dialog', (
    tester,
  ) async {
    await pumpApp(tester, location: Routes.finances);
    final count = finances.recentTransactions.value.length;
    final xp = app.core.totalXp;

    await tapAndWait(tester, find.byTooltip('Delete'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(finances.recentTransactions.value, hasLength(count - 1));
    expect(find.textContaining('deleted'), findsOneWidget);

    await tapAndWait(tester, find.text('Undo'));
    expect(finances.recentTransactions.value, hasLength(count));
    expect(app.core.totalXp, xp);

    await finish(tester);
  });
}
