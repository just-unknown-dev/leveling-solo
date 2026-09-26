/// Direction of a money movement.
enum TransactionKind {
  /// Money coming in.
  income,

  /// Money spent.
  expense,

  /// Money moved into savings or investments. Not spending: it counts toward
  /// savings rather than against the budget.
  transfer;

  static TransactionKind? tryParse(String? name) {
    for (final kind in values) {
      if (kind.name == name) return kind;
    }
    return null;
  }
}

/// Category of a transaction; each belongs to exactly one [TransactionKind].
enum FinanceCategory {
  // Income
  salary(TransactionKind.income),
  business(TransactionKind.income),
  investment(TransactionKind.income),
  gift(TransactionKind.income),
  // Expense
  food(TransactionKind.expense),
  housing(TransactionKind.expense),
  transport(TransactionKind.expense),
  bills(TransactionKind.expense),
  shopping(TransactionKind.expense),
  healthCare(TransactionKind.expense),
  entertainment(TransactionKind.expense),
  education(TransactionKind.expense),
  other(TransactionKind.expense),
  // Transfer
  savings(TransactionKind.transfer);

  const FinanceCategory(this.kind);

  final TransactionKind kind;

  /// Living costs used to size an emergency fund / passive-income target.
  bool get isEssential => switch (this) {
    food || housing || transport || bills || healthCare => true,
    _ => false,
  };

  static List<FinanceCategory> forKind(TransactionKind kind) =>
      values.where((c) => c.kind == kind).toList(growable: false);

  static FinanceCategory? tryParse(String? name) {
    for (final category in values) {
      if (category.name == name) return category;
    }
    return null;
  }
}
