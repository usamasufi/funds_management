import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:funds_management/models/transcation_model.dart';
import 'package:funds_management/models/purpose_model.dart';
import 'package:funds_management/models/expense_category_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('funds_management.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        method TEXT NOT NULL,
        name TEXT,
        paidTo TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE purposes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE expense_categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    // Seed default purposes
    const defaultPurposes = [
      'General Donation',
      'Jummah Collection',
      'Construction',
      'Maintenance',
      'Education / Madrassa',
    ];
    for (final name in defaultPurposes) {
      await db.insert('purposes', {'name': name});
    }

    // Seed default expense categories
    const defaultExpenseCategories = [
      'Utilities',
      'Maintenance',
      'Staff Salary',
      'Cleaning',
      'Events',
    ];
    for (final name in defaultExpenseCategories) {
      await db.insert('expense_categories', {'name': name});
    }
  }

  // ─── Transactions ─────────────────────────────────────────────────────────

  Future<List<TransactionModel>> fetchAllTransactions() async {
    final db = await database;
    final maps = await db.query('transactions', orderBy: 'date DESC');
    return maps.map(TransactionModel.fromMap).toList();
  }

  Future<void> insertTransaction(TransactionModel t) async {
    final db = await database;
    await db.insert(
      'transactions',
      t.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateTransaction(TransactionModel t) async {
    final db = await database;
    await db.update(
      'transactions',
      t.toMap(),
      where: 'id = ?',
      whereArgs: [t.id],
    );
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteTransactions(List<String> ids) async {
    if (ids.isEmpty) return 0;
    final db = await database;
    final placeholders = List.filled(ids.length, '?').join(',');
    return db.delete(
      'transactions',
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
  }

  // ─── Purposes ─────────────────────────────────────────────────────────────

  Future<List<PurposeModel>> fetchAllPurposes() async {
    final db = await database;
    final maps = await db.query('purposes', orderBy: 'id ASC');
    return maps.map(PurposeModel.fromMap).toList();
  }

  Future<void> insertPurpose(String name) async {
    final db = await database;
    await db.insert('purposes', {
      'name': name,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> deletePurpose(int id) async {
    final db = await database;
    await db.delete('purposes', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updatePurpose(int id, String name) async {
    final db = await database;
    await db.update(
      'purposes',
      {'name': name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deletePurposes(List<int> ids) async {
    if (ids.isEmpty) return 0;
    final db = await database;
    final placeholders = List.filled(ids.length, '?').join(',');
    return db.delete(
      'purposes',
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
  }

  // ─── Expense Categories ───────────────────────────────────────────────────

  Future<List<ExpenseCategoryModel>> fetchAllExpenseCategories() async {
    final db = await database;
    final maps = await db.query('expense_categories', orderBy: 'id ASC');
    return maps.map(ExpenseCategoryModel.fromMap).toList();
  }

  Future<void> insertExpenseCategory(String name) async {
    final db = await database;
    await db.insert('expense_categories', {
      'name': name,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> deleteExpenseCategory(int id) async {
    final db = await database;
    await db.delete('expense_categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateExpenseCategory(int id, String name) async {
    final db = await database;
    await db.update(
      'expense_categories',
      {'name': name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteExpenseCategories(List<int> ids) async {
    if (ids.isEmpty) return 0;
    final db = await database;
    final placeholders = List.filled(ids.length, '?').join(',');
    return db.delete(
      'expense_categories',
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
  }
}
