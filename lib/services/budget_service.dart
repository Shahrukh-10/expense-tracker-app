import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/budget.dart';
import '../models/expense_model.dart';

class BudgetService {
  static const String _budgetsKey = 'budgets';
  SharedPreferences? _prefs;
  bool _isInitialized = false;
  
  Future<void> initialize(SharedPreferences prefs) async {
    _prefs = prefs;
    _isInitialized = true;
  }
  
  bool get isInitialized => _isInitialized;
  
  // Get all budgets
  List<Budget> getAllBudgets() {
    if (!_isInitialized || _prefs == null) {
      print('Error getting budgets: BudgetService not initialized');
      return [];
    }
    try {
      final data = _prefs!.getString(_budgetsKey);
      if (data == null) return [];
      
      final list = jsonDecode(data) as List;
      return list.map((e) => Budget.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Error getting budgets: $e');
      return [];
    }
  }
  
  // Get budgets for a specific month
  List<Budget> getBudgetsForMonth(int month, int year) {
    return getAllBudgets()
        .where((b) => b.month == month && b.year == year && b.isActive)
        .toList();
  }
  
  // Get budget for a specific category in a month
  Budget? getBudgetForCategory(String category, int month, int year) {
    final budgets = getBudgetsForMonth(month, year);
    try {
      return budgets.firstWhere(
        (b) => b.category.toLowerCase() == category.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }
  
  // Add or update budget
  Future<void> saveBudget(Budget budget) async {
    try {
      final budgets = getAllBudgets();
      
      // Remove existing budget for same category/month/year
      budgets.removeWhere((b) =>
          b.category.toLowerCase() == budget.category.toLowerCase() &&
          b.month == budget.month &&
          b.year == budget.year);
      
      budgets.add(budget);
      await _saveBudgets(budgets);
    } catch (e) {
      print('Error saving budget: $e');
      rethrow;
    }
  }
  
  // Delete budget
  Future<void> deleteBudget(String id) async {
    try {
      final budgets = getAllBudgets();
      budgets.removeWhere((b) => b.id == id);
      await _saveBudgets(budgets);
    } catch (e) {
      print('Error deleting budget: $e');
      rethrow;
    }
  }
  
  // Save all budgets
  Future<void> _saveBudgets(List<Budget> budgets) async {
    if (!_isInitialized || _prefs == null) return;
    await _prefs!.setString(
      _budgetsKey,
      jsonEncode(budgets.map((b) => b.toJson()).toList()),
    );
  }
  
  // Get spending by category for a month from expenses
  Map<String, double> getCategorySpending(List<Expense> expenses, int month, int year) {
    final spending = <String, double>{};
    
    for (var expense in expenses) {
      if (expense.date.month == month && 
          expense.date.year == year && 
          expense.isDebit) {
        spending[expense.category] = (spending[expense.category] ?? 0) + expense.amount;
      }
    }
    
    return spending;
  }
  
  // Get budget status for all categories in a month
  List<BudgetStatus> getBudgetStatuses(List<Expense> expenses, int month, int year) {
    final budgets = getBudgetsForMonth(month, year);
    final spending = getCategorySpending(expenses, month, year);
    
    return budgets.map((budget) {
      final spent = spending[budget.category] ?? 0;
      return BudgetStatus(
        budget: budget,
        spent: spent,
        alertStatus: budget.getAlertStatus(spent),
      );
    }).toList()
      ..sort((a, b) => b.budget.getProgress(b.spent).compareTo(a.budget.getProgress(a.spent)));
  }
  
  // Get budgets that need alerts
  List<BudgetStatus> getAlertBudgets(List<Expense> expenses, int month, int year) {
    return getBudgetStatuses(expenses, month, year)
        .where((s) => s.alertStatus == BudgetAlertStatus.warning || 
                      s.alertStatus == BudgetAlertStatus.exceeded)
        .toList();
  }
  
  // Copy budgets from previous month
  Future<void> copyBudgetsFromPreviousMonth(int toMonth, int toYear) async {
    int fromMonth = toMonth - 1;
    int fromYear = toYear;
    if (fromMonth < 1) {
      fromMonth = 12;
      fromYear--;
    }
    
    final previousBudgets = getBudgetsForMonth(fromMonth, fromYear);
    
    for (var budget in previousBudgets) {
      await saveBudget(Budget(
        category: budget.category,
        limit: budget.limit,
        month: toMonth,
        year: toYear,
      ));
    }
  }
  
  // Get total budget for a month
  double getTotalBudget(int month, int year) {
    return getBudgetsForMonth(month, year)
        .fold(0.0, (sum, b) => sum + b.limit);
  }
  
  // Get total spent vs total budget
  Map<String, double> getMonthlyOverview(List<Expense> expenses, int month, int year) {
    final totalBudget = getTotalBudget(month, year);
    final spending = getCategorySpending(expenses, month, year);
    final totalSpent = spending.values.fold(0.0, (sum, v) => sum + v);
    
    return {
      'totalBudget': totalBudget,
      'totalSpent': totalSpent,
      'remaining': totalBudget - totalSpent,
      'percentUsed': totalBudget > 0 ? (totalSpent / totalBudget) * 100 : 0,
    };
  }
}

// Budget status with spending info
class BudgetStatus {
  final Budget budget;
  final double spent;
  final BudgetAlertStatus alertStatus;
  
  BudgetStatus({
    required this.budget,
    required this.spent,
    required this.alertStatus,
  });
  
  double get progress => budget.getProgress(spent);
  double get remaining => budget.getRemaining(spent);
  String get progressPercent => budget.getProgressPercent(spent);
}
