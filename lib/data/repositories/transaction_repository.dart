import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';
import '../../core/constants/app_constants.dart';

/// Repository for CRUD operations on transactions.
class TransactionRepository {
  Box<TransactionModel> get _box =>
      Hive.box<TransactionModel>(AppConstants.transactionBox);

  List<TransactionModel> getAll() {
    return _box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> add(TransactionModel transaction) async {
    await _box.put(transaction.id, transaction);
  }

  Future<void> update(TransactionModel transaction) async {
    await _box.put(transaction.id, transaction);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }

  /// All transactions for the current month
  List<TransactionModel> getThisMonth() {
    final now = DateTime.now();
    return getAll()
        .where((t) => t.date.month == now.month && t.date.year == now.year)
        .toList();
  }

  /// Transactions for a specific date range
  List<TransactionModel> getByDateRange(DateTime start, DateTime end) {
    return getAll()
        .where((t) => !t.date.isBefore(start) && !t.date.isAfter(end))
        .toList();
  }

  double getTotalIncome() {
    return getAll()
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getTotalExpenses() {
    return getAll()
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Income minus expenses
  double getBalance() => getTotalIncome() - getTotalExpenses();

  /// Expense totals grouped by category
  Map<String, double> getExpensesByCategory() {
    final map = <String, double>{};
    for (final t in getAll().where((t) => t.isExpense)) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  /// Daily expense totals for the last N days
  Map<DateTime, double> getDailyExpenses(int days) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: days - 1));
    final data = <DateTime, double>{};

    for (int i = 0; i < days; i++) {
      final day = start.add(Duration(days: i));
      data[day] = 0.0;
    }

    for (final t in getAll().where((t) => t.isExpense)) {
      final day = DateTime(t.date.year, t.date.month, t.date.day);
      if (data.containsKey(day)) {
        data[day] = (data[day] ?? 0) + t.amount;
      }
    }
    return data;
  }

  ValueListenable<Box<TransactionModel>> listenable() => _box.listenable();
}
