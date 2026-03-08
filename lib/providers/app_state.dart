import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:funds_management/database/database_helper.dart';
import 'package:funds_management/models/purpose_model.dart';
import 'package:funds_management/models/expense_category_model.dart';
import 'package:funds_management/models/transcation_model.dart';

class AppState extends ChangeNotifier {
  List<TransactionModel> _transactions = [];
  List<PurposeModel> _purposes = [];
  bool _useCompactCurrency = true;

  List<TransactionModel> get transactions => _transactions;
  List<PurposeModel> get purposes => _purposes;
  bool get useCompactCurrency => _useCompactCurrency;

  void toggleCompactCurrency() {
    _useCompactCurrency = !_useCompactCurrency;
    notifyListeners();
  }

  String _sanitizeCategory(String name) {
    return name.replaceAll(RegExp(r'\s*fund\s*', caseSensitive: false), '').trim();
  }

  String formatAmount(
    double amount, {
    bool forceCompact = false,
    bool forceFull = false,
  }) {
    if (forceFull || (!forceCompact && !_useCompactCurrency)) {
      return NumberFormat.currency(
        locale: 'en_PK',
        symbol: 'PKR ',
      ).format(amount);
    }

    if (amount >= 10000000) {
      // 1 Crore = 10,000,000
      double crore = amount / 10000000;
      return 'PKR ${crore.toStringAsFixed(crore.truncateToDouble() == crore ? 0 : 1)} Crore';
    } else if (amount >= 100000) {
      // 1 Lac = 100,000
      double lac = amount / 100000;
      return 'PKR ${lac.toStringAsFixed(lac.truncateToDouble() == lac ? 0 : 1)} Lac';
    } else {
      return NumberFormat.currency(
        locale: 'en_PK',
        symbol: 'PKR ',
      ).format(amount);
    }
  }

  double get balance {
    double total = 0;
    for (final t in _transactions) {
      if (t.type == 'donation') {
        total += t.amount;
      } else {
        total -= t.amount;
      }
    }
    return total;
  }

  double get thisWeekCollection {
    final now = DateTime.now();
    // Calculate the start of the week (Monday)
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfMonday = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day,
    );

    return _transactions
        .where((t) => t.type == 'donation' && t.date.isAfter(startOfMonday))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get thisWeekExpense {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfMonday = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day,
    );

    return _transactions
        .where((t) => t.type == 'expense' && t.date.isAfter(startOfMonday))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Call once at startup (from main before runApp or in MasjidApp).
  Future<void> loadData() async {
    final transactions = await DatabaseHelper.instance.fetchAllTransactions();
    _transactions = transactions.map((t) => t.copyWith(category: _sanitizeCategory(t.category))).toList();
    
    final purposes = await DatabaseHelper.instance.fetchAllPurposes();
    _purposes = purposes.map((p) => p.copyWith(name: _sanitizeCategory(p.name))).toList();
    
    final expenseCats = await DatabaseHelper.instance.fetchAllExpenseCategories();
    _expenseCategories = expenseCats.map((c) => c.copyWith(name: _sanitizeCategory(c.name))).toList();
    
    notifyListeners();
  }

  // ─── Transactions ──────────────────────────────────────────────────────────

  Future<void> addDonation({
    required double amount,
    required String purpose,
    required String method,
    String? name,
  }) async {
    final t = TransactionModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      amount: amount,
      type: 'donation',
      category: _sanitizeCategory(purpose),
      method: method,
      name: name?.isEmpty == true ? null : name,
    );
    await DatabaseHelper.instance.insertTransaction(t);
    _transactions.insert(0, t);
    notifyListeners();
  }

  Future<void> addExpense({
    required double amount,
    required String category,
    required String paidTo,
    String? detail,
  }) async {
    if (balance < amount) throw Exception('Insufficient Balance');
    final t = TransactionModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      amount: amount,
      type: 'expense',
      category: _sanitizeCategory(category),
      method: 'Cash',
      paidTo: paidTo,
      name: detail,
    );
    await DatabaseHelper.instance.insertTransaction(t);
    _transactions.insert(0, t);
    notifyListeners();
  }

  Future<void> updateTransaction(TransactionModel updated) async {
    await DatabaseHelper.instance.updateTransaction(updated);
    final idx = _transactions.indexWhere((t) => t.id == updated.id);
    if (idx != -1) {
      _transactions[idx] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(String id) async {
    await DatabaseHelper.instance.deleteTransaction(id);
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // ─── Purposes ─────────────────────────────────────────────────────────────

  Future<void> addPurpose(String name) async {
    final trimmed = _sanitizeCategory(name);
    if (trimmed.isEmpty) return;
    if (_purposes.any((p) => p.name.toLowerCase() == trimmed.toLowerCase())) {
      return; // duplicate
    }
    await DatabaseHelper.instance.insertPurpose(trimmed);
    _purposes = await DatabaseHelper.instance.fetchAllPurposes();
    notifyListeners();
  }

  Future<void> deletePurpose(int id) async {
    await DatabaseHelper.instance.deletePurpose(id);
    _purposes.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  // ─── Expense Categories ───────────────────────────────────────────────────

  List<ExpenseCategoryModel> _expenseCategories = [];
  List<ExpenseCategoryModel> get expenseCategories => _expenseCategories;

  Future<void> addExpenseCategory(String name) async {
    final trimmed = _sanitizeCategory(name);
    if (trimmed.isEmpty) return;
    if (_expenseCategories.any(
      (c) => c.name.toLowerCase() == trimmed.toLowerCase(),
    )) {
      return; // duplicate
    }
    await DatabaseHelper.instance.insertExpenseCategory(trimmed);
    _expenseCategories = await DatabaseHelper.instance
        .fetchAllExpenseCategories();
    notifyListeners();
  }

  Future<void> deleteExpenseCategory(int id) async {
    await DatabaseHelper.instance.deleteExpenseCategory(id);
    _expenseCategories.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}
