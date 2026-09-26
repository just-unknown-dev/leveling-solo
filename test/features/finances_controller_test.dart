import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/finances/state/finances_controller.dart';

import '../support/harness.dart';

Money inr(num amount) => Money.fromMajor(amount.toDouble(), 'INR');

void main() {
  late Harness h;

  setUp(() async => h = await Harness.create());

  test('transactions earn XP, capped per day, and deletes revoke it', () async {
    for (var i = 0; i < 12; i++) {
      await h.finances.addTransaction(
        category: FinanceCategory.food,
        amount: inr(100),
      );
    }
    expect(h.totalXp, 10 * 5);

    final first = h.finances.recentTransactions.value.first;
    await h.finances.deleteTransaction(first);
    expect(h.finances.recentTransactions.value, hasLength(11));
    expect(h.totalXp, 10 * 5, reason: 'the 11th now earns instead');
  });

  test('month totals keep transfers out of spending', () async {
    await h.finances.addTransaction(
      category: FinanceCategory.salary,
      amount: inr(50000),
    );
    await h.finances.addTransaction(
      category: FinanceCategory.food,
      amount: inr(4000),
    );
    await h.finances.addTransaction(
      category: FinanceCategory.savings,
      amount: inr(10000),
    );
    expect(h.finances.monthIncome, 50000);
    expect(h.finances.monthExpense, 4000);
    expect(h.finances.monthTransfers, 10000);
    expect(h.finances.monthNet, 46000);
  });

  test('browsing earlier months leaves the current month alone', () async {
    h.clock.value = DateTime(2026, 8, 20, 9);
    await h.finances.addTransaction(
      category: FinanceCategory.food,
      amount: inr(700),
    );
    h.clock.value = DateTime(2026, 9, 5, 9);
    await h.finances.addTransaction(
      category: FinanceCategory.food,
      amount: inr(300),
    );
    await h.finances.load();

    expect(h.finances.viewingCurrentMonth, isTrue);
    expect(h.finances.canShowNextMonth, isFalse);
    expect(h.finances.viewedMonthView.value.expense, 300);

    await h.finances.showPreviousMonth();
    expect(h.finances.viewMonth.value, YearMonth(2026, 8));
    expect(h.finances.viewedMonthView.value.expense, 700);
    expect(h.finances.monthExpense, 300, reason: 'caps use this month');

    await h.finances.showPreviousMonth();
    expect(h.finances.viewedMonthView.value.expense, 0);

    await h.finances.showCurrentMonth();
    expect(h.finances.viewedMonthView.value.expense, 300);
  });

  test('onboarding scales other currencies by purchasing power', () async {
    await h.finances.setCurrency('USD');
    await h.finances.completeOnboarding(income: 5000, balance: 10000);
    expect(h.finances.financeLevel.value, 3);
    expect(h.totalXp, 0, reason: 'the starting level never earns XP');
  });

  test('caps are converted from INR purchasing power', () async {
    // Level 1 food cap is ₹6,000 (INR-PPP).
    expect(h.finances.capFor(FinanceCategory.food), 6000);
    expect(h.finances.wouldExceedCap(FinanceCategory.food, inr(6001)), isTrue);
    expect(h.finances.capFor(FinanceCategory.education), isNull);
  });

  group('logging date', () {
    test('defaults to today and can go up to a week back', () async {
      final today = h.clock.today();
      await h.finances.addTransaction(
        category: FinanceCategory.food,
        amount: inr(100),
      );
      await h.finances.addTransaction(
        category: FinanceCategory.food,
        amount: inr(200),
        date: today.addDays(-3),
      );
      final byAmount = {
        for (final t in h.finances.recentTransactions.value)
          t.amount.major: t.date,
      };
      expect(byAmount[100], today);
      expect(byAmount[200], today.addDays(-3));
      expect(h.finances.earliestLogDate, today.addDays(-7));
    });

    test('is clamped to [today - 7, today]', () async {
      final today = h.clock.today();
      await h.finances.addTransaction(
        category: FinanceCategory.food,
        amount: inr(100),
        date: today.addDays(-30),
      );
      await h.finances.addTransaction(
        category: FinanceCategory.food,
        amount: inr(200),
        date: today.addDays(5),
      );
      final byAmount = {
        for (final t in h.finances.recentTransactions.value)
          t.amount.major: t.date,
      };
      expect(byAmount[100], today.addDays(-7));
      expect(byAmount[200], today);
      expect(h.finances.clampLogDate(today.addDays(-7)), today.addDays(-7));
      expect(h.finances.clampLogDate(today.addDays(-8)), today.addDays(-7));
    });

    test('a backdated entry earns XP on its own day', () async {
      final xpBefore = h.totalXp;
      await h.finances.addTransaction(
        category: FinanceCategory.food,
        amount: inr(100),
        date: h.clock.today().addDays(-2),
      );
      expect(h.totalXp - xpBefore, 5);
    });

    test('caps are checked against the month of the entry', () async {
      h.clock.value = DateTime(2026, 9, 3, 9);
      await h.finances.load();
      await h.finances.addTransaction(
        category: FinanceCategory.food,
        amount: inr(5900),
        date: LocalDate(2026, 8, 30),
      );
      expect(
        h.finances.spentIn(YearMonth(2026, 8), FinanceCategory.food),
        5900,
      );
      expect(
        h.finances.wouldExceedCap(
          FinanceCategory.food,
          inr(200),
          on: LocalDate(2026, 8, 31),
        ),
        isTrue,
      );
      expect(
        h.finances.wouldExceedCap(FinanceCategory.food, inr(200)),
        isFalse,
      );
    });
  });

  test(
    'restoring a deleted transaction brings back the entry and its XP',
    () async {
      await h.finances.addTransaction(
        category: FinanceCategory.food,
        amount: inr(100),
        date: h.clock.today().addDays(-1),
      );
      final xp = h.totalXp;
      final t = h.finances.recentTransactions.value.single;

      await h.finances.deleteTransaction(t);
      expect(h.finances.recentTransactions.value, isEmpty);
      expect(h.totalXp, xp - 5);

      await h.finances.restoreTransaction(t);
      expect(h.finances.recentTransactions.value.single.uid, t.uid);
      expect(h.totalXp, xp);

      // Restoring twice changes nothing.
      await h.finances.restoreTransaction(t);
      expect(h.finances.recentTransactions.value, hasLength(1));
      expect(h.totalXp, xp);
    },
  );

  test('no category is locked: any category logs at level 1', () async {
    expect(h.finances.financeLevel.value, 1);
    await h.finances.addTransaction(
      category: FinanceCategory.investment,
      amount: inr(1000),
    );
    await h.finances.addTransaction(
      category: FinanceCategory.shopping,
      amount: inr(900),
    );
    await h.finances.addTransaction(
      category: FinanceCategory.entertainment,
      amount: inr(100),
    );
    expect(h.finances.monthExpense, 1000);
    expect(h.finances.monthIncome, 1000);
    for (final category in FinanceCategory.values) {
      expect(h.finances.levelPolicy.isUnlocked(category), isTrue);
    }
  });

  group('default targets', () {
    test('are rounded to two significant figures', () {
      expect(FinancesController.friendlyAmount(1008), 1000);
      expect(FinancesController.friendlyAmount(252.4), 250);
      expect(FinancesController.friendlyAmount(20000), 20000);
      expect(FinancesController.friendlyAmount(71234), 71000);
      expect(FinancesController.friendlyAmount(7.34), 7.3);
      expect(FinancesController.friendlyAmount(0), 0);
    });

    test('follow the currency until the user sets their own', () async {
      expect(h.finances.spendingBudget.value, 20000);
      expect(h.finances.savingsGoal.value, 5000);

      await h.finances.setCurrency('USD');
      final budget = h.finances.spendingBudget.value;
      expect(budget, FinancesController.friendlyAmount(budget));
      expect(
        budget,
        FinancesController.friendlyAmount(h.finances.fromInr(20000)),
      );
      expect(
        h.finances.savingsGoal.value,
        FinancesController.friendlyAmount(h.finances.fromInr(5000)),
      );

      await h.finances.setTargets(budget: 1234, savings: 321);
      await h.finances.setCurrency('EUR');
      expect(h.finances.spendingBudget.value, 1234);
      expect(h.finances.savingsGoal.value, 321);

      await h.finances.load();
      expect(h.finances.spendingBudget.value, 1234, reason: 'saved targets');
    });
  });

  test('a qualifying month unlocks the next level, claimable once', () async {
    h.clock.value = DateTime(2026, 8, 1, 9);
    await h.finances.completeOnboarding(income: 0, balance: 0);
    expect(h.finances.financeLevel.value, 1);

    await h.finances.addTransaction(
      category: FinanceCategory.salary,
      amount: inr(30000),
    );
    h.advanceDays(1);
    await h.finances.addTransaction(
      category: FinanceCategory.housing,
      amount: inr(7000),
    );
    for (var day = 0; day < 20; day++) {
      h.advanceDays(1);
      await h.finances.addTransaction(
        category: FinanceCategory.food,
        amount: inr(200),
      );
    }

    h.clock.value = DateTime(2026, 9, 25, 9);
    await h.finances.load();
    final status = h.finances.levelUpStatus.value!;
    expect(status.eligible, isTrue);

    final before = h.totalXp;
    await h.finances.claimLevelUp();
    await h.finances.claimLevelUp();
    expect(h.finances.financeLevel.value, 2);
    expect(h.totalXp - before, 100);
    expect(h.finances.levelUpStatus.value!.eligible, isFalse);
  });
}
