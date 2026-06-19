import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/finances/data/money_transaction.dart';
import 'package:leveling_solo/features/finances/domain/finance_framework.dart';

MoneyTransaction _income(double amount, TransactionCategory category) =>
    MoneyTransaction(
      amount: amount,
      type: TransactionType.income,
      category: category,
    );

MoneyTransaction _expense(double amount, TransactionCategory category) =>
    MoneyTransaction(
      amount: amount,
      type: TransactionType.expense,
      category: category,
    );

void main() {
  group('summarize', () {
    test('returns zero totals for an empty list', () {
      final s = summarize(const []);
      expect(s.income, 0);
      expect(s.expense, 0);
      expect(s.net, 0);
    });

    test('computes income, expense and net', () {
      final s = summarize([
        _income(3000, TransactionCategory.salary),
        _expense(1200, TransactionCategory.housing),
        _expense(300, TransactionCategory.food),
      ]);
      expect(s.income, 3000);
      expect(s.expense, 1500);
      expect(s.net, 1500);
    });
  });

  group('expenseByCategory', () {
    test('ignores income and groups expenses', () {
      final map = expenseByCategory([
        _income(3000, TransactionCategory.salary),
        _expense(200, TransactionCategory.food),
        _expense(50, TransactionCategory.food),
        _expense(900, TransactionCategory.housing),
      ]);
      expect(map[TransactionCategory.food], 250);
      expect(map[TransactionCategory.housing], 900);
      expect(map.containsKey(TransactionCategory.salary), isFalse);
    });
  });

  group('MoneyTransaction.signedAmount', () {
    test('is negative for expenses and positive for income', () {
      expect(_expense(40, TransactionCategory.food).signedAmount, -40);
      expect(_income(40, TransactionCategory.salary).signedAmount, 40);
    });
  });

  group('TransactionCategory.forType', () {
    test('income returns only income categories', () {
      final cats = TransactionCategory.forType(TransactionType.income);
      expect(cats.every((c) => c.isIncome), isTrue);
      expect(cats, contains(TransactionCategory.salary));
    });

    test('expense returns only expense categories', () {
      final cats = TransactionCategory.forType(TransactionType.expense);
      expect(cats.every((c) => !c.isIncome), isTrue);
      expect(cats, contains(TransactionCategory.food));
    });
  });

  group('FinanceFramework', () {
    test('exposes a fixed 4-level path', () {
      expect(FinanceFramework.maxLevel, 4);
      expect(FinanceFramework.levels.length, 4);
      expect(FinanceFramework.forLevel(1).level, 1);
      expect(FinanceFramework.forLevel(4).level, 4);
    });

    test('clamps out-of-range levels', () {
      expect(FinanceFramework.forLevel(0).level, 1);
      expect(FinanceFramework.forLevel(99).level, 4);
    });

    test('can level up until the max', () {
      expect(FinanceFramework.canLevelUp(1), isTrue);
      expect(FinanceFramework.canLevelUp(3), isTrue);
      expect(FinanceFramework.canLevelUp(4), isFalse);
    });
  });
}
