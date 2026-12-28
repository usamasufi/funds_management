import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:funds_management/backup/funds_snapshot.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  setUp(() async {
    sqfliteFfiInit();
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute(
      'CREATE TABLE transactions (id TEXT PRIMARY KEY, date TEXT, amount REAL, type TEXT, category TEXT, method TEXT, name TEXT, paidTo TEXT)',
    );
    for (final table in ['purposes', 'expense_categories']) {
      await db.execute(
        'CREATE TABLE $table (id INTEGER PRIMARY KEY, name TEXT UNIQUE NOT NULL)',
      );
      await db.insert(table, {'id': 42, 'name': table});
    }
    await db.insert('transactions', {
      'id': 'a',
      'date': '2026-01-01T12:30:00.000',
      'amount': 12.75,
      'type': 'expense',
      'method': 'Cash',
      'category': 'Utilities',
      'paidTo': 'Vendor',
      'name': null,
    });
  });
  tearDown(() => db.close());

  test('full snapshot restores original IDs, amounts and categories', () async {
    final saved = await exportFunds(db);
    for (final table in backupTables) {
      await db.delete(table);
    }
    await importFunds(db, saved);
    expect(await exportFunds(db), saved);
  });

  test('constraint failure rolls back every table during restore', () async {
    final saved = await exportFunds(db);
    final invalid = jsonDecode(saved) as Map<String, dynamic>;
    invalid['transactions'] = [];
    invalid['expense_categories'].add({'id': 99, 'name': 'expense_categories'});
    await expectLater(
      importFunds(db, jsonEncode(invalid)),
      throwsA(isA<DatabaseException>()),
    );
    expect(await exportFunds(db), saved);
  });

  test('incomplete or newer snapshots preserve local data', () async {
    final saved = await exportFunds(db);
    for (final invalid in [
      '{"version":1,"transactions":[]}',
      '{"version":2}',
    ]) {
      await expectLater(importFunds(db, invalid), throwsFormatException);
      expect(await exportFunds(db), saved);
    }
  });
}
