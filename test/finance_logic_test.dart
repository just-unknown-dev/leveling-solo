import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/theme/app_tokens.dart';
import 'package:leveling_solo/features/finances/data/money_transaction.dart';
import 'package:leveling_solo/features/finances/domain/finance_framework.dart';

MoneyTransaction transaction({
  required FinanceCategory category,
  required Money amount,
  List<String> tags = const [],
}) => MoneyTransaction(
  uid: 't-1',
  ownerUid: 'u',
  createdAt: '2026-09-25T00:00:00Z',
  updatedAt: '2026-09-25T00:00:00Z',
  amount: amount,
  category: category,
  tags: tags,
  date: LocalDate(2026, 9, 25),
);

void main() {
  test('transactions keep exact amounts and their own currency', () {
    final original = transaction(
      category: FinanceCategory.food,
      amount: Money.tryParse('1,234.56', 'INR')!,
      tags: ['lunch', 'team'],
    );
    final back = MoneyTransaction.fromRow({...original.toMap(), 'id': 4});
    expect(back.amount, const Money(123456, 'INR'));
    expect(back.kind, TransactionKind.expense);
    expect(back.tags, ['lunch', 'team']);
    expect(back.toMap(), original.toMap());
    expect(original.toMap()['kind'], 'expense');
  });

  test('savings are transfers, not spending', () {
    final savings = transaction(
      category: FinanceCategory.savings,
      amount: const Money(500000, 'INR'),
    );
    expect(savings.kind, TransactionKind.transfer);
    expect(savings.kind.sign, '→');
  });

  test('every category has display copy', () {
    for (final category in FinanceCategory.values) {
      expect(category.title, isNotEmpty);
    }
    for (final kind in TransactionKind.values) {
      expect(kind.title, isNotEmpty);
    }
  });

  test('colours come from the theme tokens, one hue per spending slice', () {
    for (final tokens in [AppTokens.night, AppTokens.day]) {
      final expenses = FinanceCategory.forKind(TransactionKind.expense);
      final colours = {for (final c in expenses) c.colorIn(tokens)};
      expect(colours, hasLength(expenses.length));
      expect(TransactionKind.expense.colorIn(tokens), isNot(tokens.danger));
      expect(TransactionKind.income.colorIn(tokens), tokens.positive);
    }
  });
}
