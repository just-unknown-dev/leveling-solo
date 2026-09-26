import 'package:leveling_core/leveling_core.dart';

import '../data/money_transaction.dart';

/// One month of transactions with its totals in the display currency.
///
/// Built once per change of the month's transactions or the currency, so the
/// finance cards can read totals many times per build at no cost.
class FinanceMonthView {
  FinanceMonthView({
    required this.month,
    required this.transactions,
    required double Function(Money amount) toDisplay,
  }) : _toDisplay = toDisplay {
    for (final t in transactions) {
      final key = (t.kind, t.category);
      _totals[key] = (_totals[key] ?? 0) + toDisplay(t.amount);
    }
  }

  final YearMonth month;
  final List<MoneyTransaction> transactions;
  final double Function(Money amount) _toDisplay;
  final Map<(TransactionKind, FinanceCategory), double> _totals = {};

  /// Total for [kind], optionally for one [category].
  double sum(TransactionKind kind, [FinanceCategory? category]) {
    var sum = 0.0;
    for (final MapEntry(:key, :value) in _totals.entries) {
      if (key.$1 == kind && (category == null || key.$2 == category)) {
        sum += value;
      }
    }
    return sum;
  }

  double get income => sum(TransactionKind.income);
  double get expense => sum(TransactionKind.expense);
  double get transfers => sum(TransactionKind.transfer);

  /// Money not spent (transfers count as saved, not spent).
  double get net => income - expense;

  /// Spending per category, optionally only transactions tagged [tag].
  Map<FinanceCategory, double> expenseBreakdown({String? tag}) {
    final selected = tag?.trim();
    if (selected == null || selected.isEmpty) {
      return {
        for (final MapEntry(:key, :value) in _totals.entries)
          if (key.$1 == TransactionKind.expense) key.$2: value,
      };
    }
    final map = <FinanceCategory, double>{};
    for (final t in transactions) {
      if (t.kind != TransactionKind.expense || !t.tags.contains(selected)) {
        continue;
      }
      map[t.category] = (map[t.category] ?? 0) + _toDisplay(t.amount);
    }
    return map;
  }

  /// Tags used on this month's expenses, sorted.
  List<String> expenseTags() {
    final set = <String>{
      for (final t in transactions)
        if (t.kind == TransactionKind.expense) ...t.tags,
    };
    return set.toList()..sort();
  }

  /// The tags with the most spending.
  List<({String tag, double amount})> topExpenseTags({int limit = 4}) {
    final totals = <String, double>{};
    for (final t in transactions) {
      if (t.kind != TransactionKind.expense) continue;
      for (final tag in t.tags) {
        totals[tag] = (totals[tag] ?? 0) + _toDisplay(t.amount);
      }
    }
    final ranked = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [for (final e in ranked.take(limit)) (tag: e.key, amount: e.value)];
  }
}
