import 'package:flutter/material.dart';
import '../models/expense_model.dart';

/// Financial insights and analytics
class InsightsService {
  /// Get average daily spend for current month
  static double getAverageDailySpend(List<Expense> expenses) {
    final now = DateTime.now();
    final monthExpenses = expenses.where((e) =>
      e.isDebit &&
      !e.isInactive &&
      e.date.year == now.year &&
      e.date.month == now.month
    ).toList();
    
    if (monthExpenses.isEmpty) return 0;
    
    final total = monthExpenses.fold(0.0, (sum, e) => sum + e.amount);
    final daysPassed = now.day;
    
    return total / daysPassed;
  }
  
  /// Get biggest expense of the period
  static Expense? getBiggestExpense(List<Expense> expenses, {int? month, int? year}) {
    final filtered = expenses.where((e) {
      if (!e.isDebit || e.isInactive) return false;
      if (month != null && e.date.month != month) return false;
      if (year != null && e.date.year != year) return false;
      return true;
    }).toList();
    
    if (filtered.isEmpty) return null;
    
    filtered.sort((a, b) => b.amount.compareTo(a.amount));
    return filtered.first;
  }
  
  /// Get most frequent category
  static MapEntry<String, int>? getMostFrequentCategory(List<Expense> expenses, {int? month, int? year}) {
    final filtered = expenses.where((e) {
      if (!e.isDebit || e.isInactive) return false;
      if (month != null && e.date.month != month) return false;
      if (year != null && e.date.year != year) return false;
      return true;
    }).toList();
    
    if (filtered.isEmpty) return null;
    
    final categoryCount = <String, int>{};
    for (final expense in filtered) {
      categoryCount[expense.category] = (categoryCount[expense.category] ?? 0) + 1;
    }
    
    final sorted = categoryCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sorted.first;
  }
  
  /// Get expense-free days count in current month
  static int getExpenseFreeDays(List<Expense> expenses) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysPassed = now.day;
    
    final daysWithExpenses = <int>{};
    for (final expense in expenses) {
      if (expense.isDebit && 
          !expense.isInactive &&
          expense.date.year == now.year && 
          expense.date.month == now.month) {
        daysWithExpenses.add(expense.date.day);
      }
    }
    
    return daysPassed - daysWithExpenses.length;
  }
  
  /// Get spending velocity compared to last month
  static SpendingVelocity getSpendingVelocity(List<Expense> expenses) {
    final now = DateTime.now();
    final daysPassed = now.day;
    
    // Current month spending so far
    final currentMonthSpend = expenses.where((e) =>
      e.isDebit &&
      !e.isInactive &&
      e.date.year == now.year &&
      e.date.month == now.month
    ).fold(0.0, (sum, e) => sum + e.amount);
    
    // Last month spending at same point
    final lastMonth = now.month == 1 ? 12 : now.month - 1;
    final lastMonthYear = now.month == 1 ? now.year - 1 : now.year;
    
    final lastMonthSpendAtSamePoint = expenses.where((e) =>
      e.isDebit &&
      !e.isInactive &&
      e.date.year == lastMonthYear &&
      e.date.month == lastMonth &&
      e.date.day <= daysPassed
    ).fold(0.0, (sum, e) => sum + e.amount);
    
    if (lastMonthSpendAtSamePoint == 0) {
      return SpendingVelocity(
        currentAmount: currentMonthSpend,
        previousAmount: 0,
        percentageChange: 0,
        trend: SpendingTrend.neutral,
      );
    }
    
    final percentageChange = ((currentMonthSpend - lastMonthSpendAtSamePoint) / 
                              lastMonthSpendAtSamePoint * 100);
    
    return SpendingVelocity(
      currentAmount: currentMonthSpend,
      previousAmount: lastMonthSpendAtSamePoint,
      percentageChange: percentageChange,
      trend: percentageChange > 10 
          ? SpendingTrend.faster 
          : percentageChange < -10 
              ? SpendingTrend.slower 
              : SpendingTrend.neutral,
    );
  }
  
  /// Get remaining days budget
  static RemainingBudget getRemainingDaysBudget(List<Expense> expenses, double monthlyBudget) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final remainingDays = daysInMonth - now.day;
    
    final spent = expenses.where((e) =>
      e.isDebit &&
      !e.isInactive &&
      e.date.year == now.year &&
      e.date.month == now.month
    ).fold(0.0, (sum, e) => sum + e.amount);
    
    final remaining = monthlyBudget - spent;
    final perDayBudget = remainingDays > 0 ? remaining / remainingDays : 0.0;
    
    return RemainingBudget(
      totalRemaining: remaining,
      perDayBudget: perDayBudget.toDouble(),
      remainingDays: remainingDays,
      isOverBudget: remaining < 0,
    );
  }
  
  /// Get 50/30/20 budget split analysis
  static BudgetSplitAnalysis get503020Analysis(List<Expense> expenses, double totalIncome) {
    final now = DateTime.now();
    final monthExpenses = expenses.where((e) =>
      e.isDebit &&
      !e.isInactive &&
      e.date.year == now.year &&
      e.date.month == now.month
    ).toList();
    
    // Categorize expenses
    double needs = 0;
    double wants = 0;
    
    final needsCategories = ['bills', 'groceries', 'medical', 'transport', 'education'];
    final wantsCategories = ['entertainment', 'shopping', 'food', 'travel'];
    
    for (final expense in monthExpenses) {
      final categoryLower = expense.category.toLowerCase();
      if (needsCategories.any((c) => categoryLower.contains(c))) {
        needs += expense.amount;
      } else if (wantsCategories.any((c) => categoryLower.contains(c))) {
        wants += expense.amount;
      } else {
        // Default to wants for unknown categories
        wants += expense.amount;
      }
    }
    
    final savings = totalIncome - needs - wants;
    
    return BudgetSplitAnalysis(
      needs: needs,
      wants: wants,
      savings: savings > 0 ? savings : 0,
      needsPercentage: totalIncome > 0 ? (needs / totalIncome * 100) : 0,
      wantsPercentage: totalIncome > 0 ? (wants / totalIncome * 100) : 0,
      savingsPercentage: totalIncome > 0 ? ((savings > 0 ? savings : 0) / totalIncome * 100) : 0,
      targetNeedsPercentage: 50,
      targetWantsPercentage: 30,
      targetSavingsPercentage: 20,
    );
  }
  
  /// Get time of day analysis
  static TimeOfDayAnalysis getTimeOfDayAnalysis(List<Expense> expenses) {
    final now = DateTime.now();
    final monthExpenses = expenses.where((e) =>
      e.isDebit &&
      !e.isInactive &&
      e.date.year == now.year &&
      e.date.month == now.month
    ).toList();
    
    double morningSpend = 0; // 6-12
    double afternoonSpend = 0; // 12-18
    double eveningSpend = 0; // 18-22
    double nightSpend = 0; // 22-6
    
    for (final expense in monthExpenses) {
      final hour = expense.date.hour;
      if (hour >= 6 && hour < 12) {
        morningSpend += expense.amount;
      } else if (hour >= 12 && hour < 18) {
        afternoonSpend += expense.amount;
      } else if (hour >= 18 && hour < 22) {
        eveningSpend += expense.amount;
      } else {
        nightSpend += expense.amount;
      }
    }
    
    final total = morningSpend + afternoonSpend + eveningSpend + nightSpend;
    
    return TimeOfDayAnalysis(
      morningSpend: morningSpend,
      afternoonSpend: afternoonSpend,
      eveningSpend: eveningSpend,
      nightSpend: nightSpend,
      peakTime: _getPeakTime(morningSpend, afternoonSpend, eveningSpend, nightSpend),
      morningPercentage: total > 0 ? morningSpend / total * 100 : 0,
      afternoonPercentage: total > 0 ? afternoonSpend / total * 100 : 0,
      eveningPercentage: total > 0 ? eveningSpend / total * 100 : 0,
      nightPercentage: total > 0 ? nightSpend / total * 100 : 0,
    );
  }
  
  static String _getPeakTime(double morning, double afternoon, double evening, double night) {
    final max = [morning, afternoon, evening, night].reduce((a, b) => a > b ? a : b);
    if (max == morning) return 'Morning (6AM-12PM)';
    if (max == afternoon) return 'Afternoon (12PM-6PM)';
    if (max == evening) return 'Evening (6PM-10PM)';
    return 'Night (10PM-6AM)';
  }
  
  /// Get weekday vs weekend comparison
  static WeekdayWeekendComparison getWeekdayWeekendComparison(List<Expense> expenses) {
    final now = DateTime.now();
    final monthExpenses = expenses.where((e) =>
      e.isDebit &&
      !e.isInactive &&
      e.date.year == now.year &&
      e.date.month == now.month
    ).toList();
    
    double weekdaySpend = 0;
    double weekendSpend = 0;
    int weekdayCount = 0;
    int weekendCount = 0;
    
    for (final expense in monthExpenses) {
      final weekday = expense.date.weekday;
      if (weekday >= 6) {
        weekendSpend += expense.amount;
        weekendCount++;
      } else {
        weekdaySpend += expense.amount;
        weekdayCount++;
      }
    }
    
    return WeekdayWeekendComparison(
      weekdayTotal: weekdaySpend,
      weekendTotal: weekendSpend,
      weekdayAverage: weekdayCount > 0 ? weekdaySpend / weekdayCount : 0,
      weekendAverage: weekendCount > 0 ? weekendSpend / weekendCount : 0,
      weekdayTransactions: weekdayCount,
      weekendTransactions: weekendCount,
    );
  }
  
  /// Get merchant ranking (top places by spend)
  static List<MerchantRanking> getMerchantRanking(List<Expense> expenses, {int limit = 10}) {
    final now = DateTime.now();
    final monthExpenses = expenses.where((e) =>
      e.isDebit &&
      !e.isInactive &&
      e.date.year == now.year &&
      e.date.month == now.month
    ).toList();
    
    final merchantSpend = <String, double>{};
    final merchantCount = <String, int>{};
    
    for (final expense in monthExpenses) {
      // Use description as merchant if senderName is not available
      final merchant = expense.senderName?.isNotEmpty == true 
          ? expense.senderName! 
          : expense.description;
      
      merchantSpend[merchant] = (merchantSpend[merchant] ?? 0) + expense.amount;
      merchantCount[merchant] = (merchantCount[merchant] ?? 0) + 1;
    }
    
    final rankings = merchantSpend.entries.map((e) => MerchantRanking(
      name: e.key,
      totalSpend: e.value,
      transactionCount: merchantCount[e.key] ?? 0,
    )).toList();
    
    rankings.sort((a, b) => b.totalSpend.compareTo(a.totalSpend));
    
    return rankings.take(limit).toList();
  }
  
  /// Get payment method distribution
  static List<PaymentMethodSplit> getPaymentMethodSplit(List<Expense> expenses) {
    final now = DateTime.now();
    final monthExpenses = expenses.where((e) =>
      e.isDebit &&
      !e.isInactive &&
      e.date.year == now.year &&
      e.date.month == now.month
    ).toList();
    
    final methodSpend = <String, double>{};
    final methodCount = <String, int>{};
    
    for (final expense in monthExpenses) {
      final method = expense.paymentMethod;
      methodSpend[method] = (methodSpend[method] ?? 0) + expense.amount;
      methodCount[method] = (methodCount[method] ?? 0) + 1;
    }
    
    final total = methodSpend.values.fold(0.0, (a, b) => a + b);
    
    return methodSpend.entries.map((e) => PaymentMethodSplit(
      method: e.key,
      amount: e.value,
      percentage: total > 0 ? e.value / total * 100 : 0,
      transactionCount: methodCount[e.key] ?? 0,
      color: _getPaymentMethodColor(e.key),
    )).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
  }
  
  static Color _getPaymentMethodColor(String method) {
    switch (method.toLowerCase()) {
      case 'upi':
        return const Color(0xFF667EEA);
      case 'card':
      case 'credit card':
      case 'debit card':
        return const Color(0xFFF59E0B);
      case 'cash':
        return const Color(0xFF10B981);
      case 'netbanking':
        return const Color(0xFF3B82F6);
      case 'wallet':
        return const Color(0xFF8B5CF6);
      default:
        return const Color(0xFF64748B);
    }
  }
}

// Data classes for insights
enum SpendingTrend { faster, slower, neutral }

class SpendingVelocity {
  final double currentAmount;
  final double previousAmount;
  final double percentageChange;
  final SpendingTrend trend;
  
  SpendingVelocity({
    required this.currentAmount,
    required this.previousAmount,
    required this.percentageChange,
    required this.trend,
  });
}

class RemainingBudget {
  final double totalRemaining;
  final double perDayBudget;
  final int remainingDays;
  final bool isOverBudget;
  
  RemainingBudget({
    required this.totalRemaining,
    required this.perDayBudget,
    required this.remainingDays,
    required this.isOverBudget,
  });
}

class BudgetSplitAnalysis {
  final double needs;
  final double wants;
  final double savings;
  final double needsPercentage;
  final double wantsPercentage;
  final double savingsPercentage;
  final double targetNeedsPercentage;
  final double targetWantsPercentage;
  final double targetSavingsPercentage;
  
  BudgetSplitAnalysis({
    required this.needs,
    required this.wants,
    required this.savings,
    required this.needsPercentage,
    required this.wantsPercentage,
    required this.savingsPercentage,
    required this.targetNeedsPercentage,
    required this.targetWantsPercentage,
    required this.targetSavingsPercentage,
  });
  
  bool get isNeedsOnTarget => needsPercentage <= targetNeedsPercentage;
  bool get isWantsOnTarget => wantsPercentage <= targetWantsPercentage;
  bool get isSavingsOnTarget => savingsPercentage >= targetSavingsPercentage;
}

class TimeOfDayAnalysis {
  final double morningSpend;
  final double afternoonSpend;
  final double eveningSpend;
  final double nightSpend;
  final String peakTime;
  final double morningPercentage;
  final double afternoonPercentage;
  final double eveningPercentage;
  final double nightPercentage;
  
  TimeOfDayAnalysis({
    required this.morningSpend,
    required this.afternoonSpend,
    required this.eveningSpend,
    required this.nightSpend,
    required this.peakTime,
    required this.morningPercentage,
    required this.afternoonPercentage,
    required this.eveningPercentage,
    required this.nightPercentage,
  });
}

class WeekdayWeekendComparison {
  final double weekdayTotal;
  final double weekendTotal;
  final double weekdayAverage;
  final double weekendAverage;
  final int weekdayTransactions;
  final int weekendTransactions;
  
  WeekdayWeekendComparison({
    required this.weekdayTotal,
    required this.weekendTotal,
    required this.weekdayAverage,
    required this.weekendAverage,
    required this.weekdayTransactions,
    required this.weekendTransactions,
  });
  
  String get higherSpendPeriod => weekendAverage > weekdayAverage ? 'Weekend' : 'Weekday';
}

class MerchantRanking {
  final String name;
  final double totalSpend;
  final int transactionCount;
  
  MerchantRanking({
    required this.name,
    required this.totalSpend,
    required this.transactionCount,
  });
}

class PaymentMethodSplit {
  final String method;
  final double amount;
  final double percentage;
  final int transactionCount;
  final Color color;
  
  PaymentMethodSplit({
    required this.method,
    required this.amount,
    required this.percentage,
    required this.transactionCount,
    required this.color,
  });
}
