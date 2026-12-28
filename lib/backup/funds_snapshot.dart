import 'dart:convert';

import 'package:funds_management/models/transcation_model.dart';
import 'package:sqflite/sqflite.dart';

const backupTables = ['transactions', 'purposes', 'expense_categories'];

Future<String> exportFunds(Database db) => db.transaction((txn) async {
  final data = <String, Object>{'version': 1};
  for (final table in backupTables) {
    data[table] = await txn.query(table, orderBy: 'id');
  }
  return jsonEncode(data);
});

Map<String, List<Map<String, Object?>>> decodeFunds(String encoded) {
  final data = jsonDecode(encoded);
  if (data is! Map || data['version'] != 1) {
    throw const FormatException('Unsupported backup format');
  }
  final result = <String, List<Map<String, Object?>>>{};
  for (final table in backupTables) {
    final rows = data[table];
    if (rows is! List) throw const FormatException('Missing backup table');
    result[table] = [for (final row in rows) _validatedRow(table, row)];
  }
  return result;
}

Map<String, Object?> _validatedRow(String table, dynamic row) {
  if (row is! Map<String, dynamic>) throw const FormatException('Invalid row');
  if (table == 'transactions') {
    final entry = TransactionModel.fromMap(row);
    if (entry.id.isEmpty ||
        !entry.amount.isFinite ||
        !{'expense', 'donation'}.contains(entry.type)) {
      throw const FormatException('Invalid transaction');
    }
    return entry.toMap();
  }
  if (row['id'] is! int || row['name'] is! String) {
    throw const FormatException('Invalid category');
  }
  return {'id': row['id'], 'name': row['name']};
}

Future<void> importFunds(Database db, String encoded) async {
  final tables = decodeFunds(encoded);
  await db.transaction((txn) async {
    final batch = txn.batch();
    for (final table in tables.entries) {
      batch.delete(table.key);
      for (final row in table.value) {
        batch.insert(table.key, row);
      }
    }
    await batch.commit(noResult: true);
  });
}
