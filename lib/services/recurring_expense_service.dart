import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/recurring_expense.dart';

class RecurringExpenseService {
  static const String _recurringKey = 'recurring_expenses';
  SharedPreferences? _prefs;
  bool _isInitialized = false;
  
  Future<void> initialize(SharedPreferences prefs) async {
    _prefs = prefs;
    _isInitialized = true;
  }
  
  bool get isInitialized => _isInitialized;
  
  // Get all recurring expenses
  List<RecurringExpense> getAllRecurringExpenses() {
    if (!_isInitialized || _prefs == null) {
      print('Error getting recurring expenses: Service not initialized');
      return [];
    }
    try {
      final data = _prefs!.getString(_recurringKey);
      if (data == null) return [];
      
      final list = jsonDecode(data) as List;
      return list.map((e) => RecurringExpense.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Error getting recurring expenses: $e');
      return [];
    }
  }
  
  // Get active recurring expenses
  List<RecurringExpense> getActiveRecurringExpenses() {
    return getAllRecurringExpenses().where((e) => e.isActive).toList();
  }
  
  // Get recurring expenses by status
  List<RecurringExpense> getByStatus(RecurringExpenseStatus status) {
    return getActiveRecurringExpenses().where((e) => e.getStatus() == status).toList();
  }
  
  // Get expenses due today
  List<RecurringExpense> getDueToday() {
    return getActiveRecurringExpenses().where((e) => e.isDueToday() && !e.isPaidForCurrentCycle()).toList();
  }
  
  // Get expenses due within N days
  List<RecurringExpense> getDueWithinDays(int days) {
    return getActiveRecurringExpenses().where((e) => e.isDueWithinDays(days) && !e.isPaidForCurrentCycle()).toList();
  }
  
  // Get overdue expenses
  List<RecurringExpense> getOverdue() {
    return getActiveRecurringExpenses().where((e) => e.isOverdue()).toList();
  }
  
  // Add recurring expense
  Future<void> addRecurringExpense(RecurringExpense expense) async {
    try {
      final expenses = getAllRecurringExpenses();
      expenses.add(expense);
      await _saveExpenses(expenses);
    } catch (e) {
      print('Error adding recurring expense: $e');
      rethrow;
    }
  }
  
  // Update recurring expense
  Future<void> updateRecurringExpense(RecurringExpense expense) async {
    try {
      final expenses = getAllRecurringExpenses();
      final index = expenses.indexWhere((e) => e.id == expense.id);
      if (index != -1) {
        expenses[index] = expense;
        await _saveExpenses(expenses);
      }
    } catch (e) {
      print('Error updating recurring expense: $e');
      rethrow;
    }
  }
  
  // Mark as paid
  Future<void> markAsPaid(String id, DateTime paymentDate) async {
    try {
      final expenses = getAllRecurringExpenses();
      final index = expenses.indexWhere((e) => e.id == id);
      if (index != -1) {
        final expense = expenses[index];
        final updatedPaidDates = [...expense.paidDates, paymentDate];
        expenses[index] = expense.copyWith(paidDates: updatedPaidDates);
        await _saveExpenses(expenses);
      }
    } catch (e) {
      print('Error marking as paid: $e');
      rethrow;
    }
  }
  
  // Toggle active status
  Future<void> toggleActive(String id) async {
    try {
      final expenses = getAllRecurringExpenses();
      final index = expenses.indexWhere((e) => e.id == id);
      if (index != -1) {
        final expense = expenses[index];
        expenses[index] = expense.copyWith(isActive: !expense.isActive);
        await _saveExpenses(expenses);
      }
    } catch (e) {
      print('Error toggling active: $e');
      rethrow;
    }
  }
  
  // Delete recurring expense
  Future<void> deleteRecurringExpense(String id) async {
    try {
      final expenses = getAllRecurringExpenses();
      expenses.removeWhere((e) => e.id == id);
      await _saveExpenses(expenses);
    } catch (e) {
      print('Error deleting recurring expense: $e');
      rethrow;
    }
  }
  
  // Save expenses
  Future<void> _saveExpenses(List<RecurringExpense> expenses) async {
    if (!_isInitialized || _prefs == null) return;
    await _prefs!.setString(
      _recurringKey,
      jsonEncode(expenses.map((e) => e.toJson()).toList()),
    );
  }
  
  // Get monthly recurring total
  double getMonthlyTotal() {
    final expenses = getActiveRecurringExpenses();
    double total = 0;
    
    for (var expense in expenses) {
      switch (expense.frequency) {
        case RecurrenceFrequency.daily:
          total += expense.amount * 30;
          break;
        case RecurrenceFrequency.weekly:
          total += expense.amount * 4.33;
          break;
        case RecurrenceFrequency.biweekly:
          total += expense.amount * 2.17;
          break;
        case RecurrenceFrequency.monthly:
          total += expense.amount;
          break;
        case RecurrenceFrequency.quarterly:
          total += expense.amount / 3;
          break;
        case RecurrenceFrequency.yearly:
          total += expense.amount / 12;
          break;
      }
    }
    
    return total;
  }
  
  // Get yearly recurring total
  double getYearlyTotal() {
    final expenses = getActiveRecurringExpenses();
    double total = 0;
    
    for (var expense in expenses) {
      switch (expense.frequency) {
        case RecurrenceFrequency.daily:
          total += expense.amount * 365;
          break;
        case RecurrenceFrequency.weekly:
          total += expense.amount * 52;
          break;
        case RecurrenceFrequency.biweekly:
          total += expense.amount * 26;
          break;
        case RecurrenceFrequency.monthly:
          total += expense.amount * 12;
          break;
        case RecurrenceFrequency.quarterly:
          total += expense.amount * 4;
          break;
        case RecurrenceFrequency.yearly:
          total += expense.amount;
          break;
      }
    }
    
    return total;
  }
  
  // Get summary grouped by category
  Map<String, double> getCategorySummary() {
    final expenses = getActiveRecurringExpenses();
    final summary = <String, double>{};
    
    for (var expense in expenses) {
      double monthlyAmount;
      switch (expense.frequency) {
        case RecurrenceFrequency.daily:
          monthlyAmount = expense.amount * 30;
          break;
        case RecurrenceFrequency.weekly:
          monthlyAmount = expense.amount * 4.33;
          break;
        case RecurrenceFrequency.biweekly:
          monthlyAmount = expense.amount * 2.17;
          break;
        case RecurrenceFrequency.monthly:
          monthlyAmount = expense.amount;
          break;
        case RecurrenceFrequency.quarterly:
          monthlyAmount = expense.amount / 3;
          break;
        case RecurrenceFrequency.yearly:
          monthlyAmount = expense.amount / 12;
          break;
      }
      
      summary[expense.category] = (summary[expense.category] ?? 0) + monthlyAmount;
    }
    
    return summary;
  }
}
