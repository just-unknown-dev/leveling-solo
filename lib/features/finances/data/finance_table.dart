import 'package:just_database/just_database.dart';

import 'money_transaction.dart';

/// ORM table mapping for [MoneyTransaction].
class MoneyTransactionTable extends DbTable<MoneyTransaction> {
  @override
  String get tableName => 'transactions';

  @override
  List<DbColumn> get columns => [
    DbColumn.real('amount', defaultValue: 0),
    DbColumn.text('type', notNull: true),
    DbColumn.text('category', defaultValue: 'other'),
    DbColumn.text('subcategory', defaultValue: ''),
    DbColumn.text('tags_json', defaultValue: '[]'),
    DbColumn.text('note', defaultValue: ''),
    DbColumn.text('date', notNull: true),
    DbColumn.text('created_at'),
    DbColumn.boolean('synced', defaultValue: false),
  ];

  @override
  MoneyTransaction fromRow(Map<String, dynamic> row) =>
      MoneyTransaction.fromRow(row);
}
