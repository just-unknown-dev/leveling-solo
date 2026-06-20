import 'dart:convert';

import 'package:just_database/just_database.dart';

import '../../../core/util/date_keys.dart';
import '../domain/finance_framework.dart';

/// A single money movement — either income or an expense.
class MoneyTransaction extends DbRecord {
  MoneyTransaction({
    super.id,
    required this.amount,
    required this.type,
    required this.category,
    this.subcategory = '',
    this.tags = const [],
    this.note = '',
    String? date,
    String? createdAt,
    this.synced = false,
  }) : date = date ?? todayKey(),
       createdAt = createdAt ?? DateTime.now().toIso8601String();

  final double amount;
  final TransactionType type;
  final TransactionCategory category;
  final String subcategory;
  final List<String> tags;
  final String note;
  final String date; // yyyy-MM-dd
  final String createdAt;
  final bool synced;

  /// Positive for income, negative for expenses.
  double get signedAmount => amount * type.sign;

  String get label => note.trim().isEmpty ? category.title : note.trim();

  @override
  Map<String, dynamic> toMap() => {
    'amount': amount,
    'type': type.name,
    'category': category.name,
    'subcategory': subcategory,
    'tags_json': jsonEncode(tags),
    'note': note,
    'date': date,
    'created_at': createdAt,
    'synced': synced,
  };

  MoneyTransaction copyWith({
    int? id,
    double? amount,
    TransactionType? type,
    TransactionCategory? category,
    String? subcategory,
    List<String>? tags,
    String? note,
    String? date,
    String? createdAt,
    bool? synced,
  }) => MoneyTransaction(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    type: type ?? this.type,
    category: category ?? this.category,
    subcategory: subcategory ?? this.subcategory,
    tags: tags ?? this.tags,
    note: note ?? this.note,
    date: date ?? this.date,
    createdAt: createdAt ?? this.createdAt,
    synced: synced ?? this.synced,
  );

  static MoneyTransaction fromRow(Map<String, dynamic> row) => MoneyTransaction(
    id: row['id'] as int?,
    amount: (row['amount'] as num?)?.toDouble() ?? 0,
    type: TransactionType.fromName(row['type'] as String? ?? 'expense'),
    category: TransactionCategory.fromName(
      row['category'] as String? ?? 'other',
    ),
    subcategory: (row['subcategory'] as String? ?? '').trim(),
    tags: _decodeTags(row['tags_json']),
    note: row['note'] as String? ?? '',
    date: row['date'] as String?,
    createdAt: row['created_at'] as String?,
    synced: _asDbBool(row['synced']),
  );
}

/// Income / expense / net totals for a set of transactions.
typedef MonthSummary = ({double income, double expense, double net});

/// Pure aggregation of transactions into income/expense/net totals.
MonthSummary summarize(Iterable<MoneyTransaction> transactions) {
  var income = 0.0, expense = 0.0;
  for (final t in transactions) {
    if (t.type == TransactionType.income) {
      income += t.amount;
    } else {
      expense += t.amount;
    }
  }
  return (income: income, expense: expense, net: income - expense);
}

/// Sums expense transactions by category (income is ignored).
Map<TransactionCategory, double> expenseByCategory(
  Iterable<MoneyTransaction> transactions,
) {
  final map = <TransactionCategory, double>{};
  for (final t in transactions) {
    if (t.type != TransactionType.expense) continue;
    map[t.category] = (map[t.category] ?? 0) + t.amount;
  }
  return map;
}

/// Coerces just_database's loosely-typed boolean values to a [bool].
bool _asDbBool(dynamic v) => v == true || v == 1 || v == '1' || v == 'true';

List<String> _decodeTags(dynamic raw) {
  if (raw is! String || raw.trim().isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return decoded
          .whereType<String>()
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false);
    }
  } catch (_) {
    // Fallback to comma-separated tags for forward/backward compatibility.
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
  }
  return const [];
}
