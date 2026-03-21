import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/expense_model.dart';

class StorageService {
  static const String key = 'expenses';
  static const String dateRangeKey = 'date_range';
  late SharedPreferences _prefs;

  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      print('Storage initialized successfully');
    } catch (e) {
      print('Error initializing storage: $e');
      rethrow;
    }
  }

  // ===================== DATE RANGE PERSISTENCE =====================
  
  // Save selected date range
  Future<void> saveDateRange(DateTime? startDate, DateTime? endDate) async {
    try {
      if (startDate == null || endDate == null) {
        await _prefs.remove(dateRangeKey);
      } else {
        final data = {
          'startDate': startDate.toIso8601String(),
          'endDate': endDate.toIso8601String(),
        };
        await _prefs.setString(dateRangeKey, jsonEncode(data));
      }
      print('Date range saved: $startDate to $endDate');
    } catch (e) {
      print('Error saving date range: $e');
    }
  }
  
  // Get saved date range (null means "show all")
  Map<String, DateTime?>? getSavedDateRange() {
    try {
      final data = _prefs.getString(dateRangeKey);
      if (data == null) return null;
      
      final json = jsonDecode(data) as Map<String, dynamic>;
      return {
        'startDate': DateTime.parse(json['startDate'] as String),
        'endDate': DateTime.parse(json['endDate'] as String),
      };
    } catch (e) {
      print('Error getting saved date range: $e');
      return null;
    }
  }

  // ===================== EXPENSE OPERATIONS =====================

  // In-memory cache to avoid repeated JSON parsing and prevent race conditions
  List<Expense>? _cachedExpenses;

  // Add new expense
  Future<void> addExpense(Expense expense) async {
    try {
      final all = getAllExpenses();
      all.add(expense);
      _cachedExpenses = List.from(all);
      await _prefs.setString(key, jsonEncode(all.map((e) => e.toJson()).toList()));
    } catch (e) {
      print('Error adding expense: $e');
      rethrow;
    }
  }

  // Add multiple expenses in a single write (prevents race conditions in loops)
  Future<void> addExpensesBatch(List<Expense> expenses) async {
    if (expenses.isEmpty) return;
    try {
      final all = getAllExpenses();
      all.addAll(expenses);
      _cachedExpenses = List.from(all);
      await _prefs.setString(key, jsonEncode(all.map((e) => e.toJson()).toList()));
    } catch (e) {
      print('Error batch adding expenses: $e');
      rethrow;
    }
  }

  // Get all expenses
  List<Expense> getAllExpenses() {
    try {
      if (_cachedExpenses != null) return List.from(_cachedExpenses!);

      final data = _prefs.getString(key);
      if (data == null) return [];

      final list = jsonDecode(data) as List;
      final expenses = list.map((e) => Expense.fromJson(e)).toList();
      _cachedExpenses = List.from(expenses);
      return expenses;
    } catch (e) {
      print('Error getting expenses: $e');
      return [];
    }
  }

  // Invalidate cache (call after external changes)
  void invalidateCache() {
    _cachedExpenses = null;
  }

  // Get expenses for a specific date
  List<Expense> getExpensesByDate(DateTime date) {
    try {
      final allExpenses = getAllExpenses();
      return allExpenses
          .where((expense) =>
              expense.date.year == date.year &&
              expense.date.month == date.month &&
              expense.date.day == date.day)
          .toList();
    } catch (e) {
      print('Error getting expenses by date: $e');
      return [];
    }
  }

  // Get expenses for a date range
  List<Expense> getExpensesByDateRange(DateTime startDate, DateTime endDate) {
    try {
      final allExpenses = getAllExpenses();
      // Normalize to start of day and end of day
      final start = DateTime(startDate.year, startDate.month, startDate.day);
      final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
      
      return allExpenses
          .where((expense) =>
              !expense.date.isBefore(start) && !expense.date.isAfter(end))
          .toList();
    } catch (e) {
      print('Error getting expenses by date range: $e');
      return [];
    }
  }

  // Get expenses by category
  List<Expense> getExpensesByCategory(String category) {
    try {
      final allExpenses = getAllExpenses();
      return allExpenses.where((expense) => expense.category == category).toList();
    } catch (e) {
      print('Error getting expenses by category: $e');
      return [];
    }
  }

  // Get monthly summary
  Map<String, double> getMonthlySummary(DateTime date) {
    try {
      final allExpenses = getAllExpenses();
      final monthExpenses = allExpenses.where((expense) =>
          expense.date.year == date.year && expense.date.month == date.month);

      final summary = <String, double>{};
      for (var expense in monthExpenses) {
        summary[expense.category] = (summary[expense.category] ?? 0) + expense.amount;
      }
      return summary;
    } catch (e) {
      print('Error getting monthly summary: $e');
      return {};
    }
  }

  // Get daily total
  double getDailyTotal(DateTime date) {
    try {
      final expenses = getExpensesByDate(date);
      return expenses.fold(0, (sum, expense) => sum + expense.amount);
    } catch (e) {
      print('Error getting daily total: $e');
      return 0;
    }
  }

  // Get monthly total
  double getMonthlyTotal(DateTime date) {
    try {
      final allExpenses = getAllExpenses();
      final monthExpenses = allExpenses
          .where((expense) => expense.date.year == date.year && expense.date.month == date.month)
          .toList();
      return monthExpenses.fold(0, (sum, expense) => sum + expense.amount);
    } catch (e) {
      print('Error getting monthly total: $e');
      return 0;
    }
  }

  // Update expense
  Future<void> updateExpense(String id, Expense expense) async {
    try {
      final all = getAllExpenses();
      final index = all.indexWhere((e) => e.id == id);
      if (index != -1) {
        all[index] = expense;
        _cachedExpenses = List.from(all);
        await _prefs.setString(key, jsonEncode(all.map((e) => e.toJson()).toList()));
      }
    } catch (e) {
      print('Error updating expense: $e');
      rethrow;
    }
  }

  // Delete expense
  Future<void> deleteExpense(String id) async {
    try {
      final all = getAllExpenses();
      all.removeWhere((e) => e.id == id);
      _cachedExpenses = List.from(all);
      await _prefs.setString(key, jsonEncode(all.map((e) => e.toJson()).toList()));
    } catch (e) {
      print('Error deleting expense: $e');
      rethrow;
    }
  }

  // Clear all expenses
  Future<void> clearAllExpenses() async {
    try {
      _cachedExpenses = [];
      await _prefs.remove(key);
    } catch (e) {
      print('Error clearing expenses: $e');
      rethrow;
    }
  }

  // Export expenses as JSON
  List<Map<String, dynamic>> exportAsJson() {
    try {
      final allExpenses = getAllExpenses();
      return allExpenses.map((e) => e.toJson()).toList();
    } catch (e) {
      print('Error exporting expenses: $e');
      return [];
    }
  }

  // Get recent expenses
  List<Expense> getRecentExpenses({int limit = 10}) {
    try {
      final all = getAllExpenses();
      all.sort((a, b) => b.date.compareTo(a.date));
      return all.take(limit).toList();
    } catch (e) {
      print('Error getting recent expenses: $e');
      return [];
    }
  }

  // Search expenses
  List<Expense> searchExpenses(String query) {
    try {
      final allExpenses = getAllExpenses();
      return allExpenses
          .where((expense) =>
              expense.description.toLowerCase().contains(query.toLowerCase()) ||
              expense.category.toLowerCase().contains(query.toLowerCase()))
          .toList();
    } catch (e) {
      print('Error searching expenses: $e');
      return [];
    }
  }
}
