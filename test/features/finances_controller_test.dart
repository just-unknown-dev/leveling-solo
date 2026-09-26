import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';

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
