import 'package:just_database/just_database.dart';

import '../../../core/data/database/sync_record.dart';
import 'money_transaction.dart';

/// ORM table mapping for [MoneyTransaction].
class MoneyTransactionTable extends DbTable<MoneyTransaction> {
  @override
  String get tableName => 'transactions';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('kind', notNull: true),
    DbColumn.text('category', notNull: true),
    DbColumn.integer('amount_minor', notNull: true),
    DbColumn.text('currency', notNull: true),
    DbColumn.text('subcategory', defaultValue: ''),
    DbColumn.text('tags_json', defaultValue: '[]'),
    DbColumn.text('note', defaultValue: ''),
    DbColumn.text('date', notNull: true),
  ];

  @override
  MoneyTransaction fromRow(Map<String, dynamic> row) =>
      MoneyTransaction.fromRow(row);
}
