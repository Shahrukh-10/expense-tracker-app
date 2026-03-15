import '../models/expense_model.dart';

/// Service for comparing spending across periods
class ComparisonService {
  
  /// Compare two periods
  PeriodComparison comparePeriods(
    List<Expense> expenses,
    DateTime period1Start,
    DateTime period1End,
    DateTime period2Start,
    DateTime period2End,
  ) {
    final period1Expenses = _getExpensesInRange(expenses, period1Start, period1End);
    final period2Expenses = _getExpensesInRange(expenses, period2Start, period2End);
    
    final period1Total = _calculateTotal(period1Expenses);
    final period2Total = _calculateTotal(period2Expenses);
    
    final difference = period1Total - period2Total;
    final percentChange = period2Total > 0 
        ? ((period1Total - period2Total) / period2Total * 100)
        : (period1Total > 0 ? 100 : 0);
    
    // Compare by category
    final period1ByCategory = _groupByCategory(period1Expenses);
    final period2ByCategory = _groupByCategory(period2Expenses);
    
    final categoryComparisons = <String, CategoryComparison>{};
    final allCategories = {...period1ByCategory.keys, ...period2ByCategory.keys};
    
    for (final category in allCategories) {
      final p1 = period1ByCategory[category] ?? 0;
      final p2 = period2ByCategory[category] ?? 0;
      categoryComparisons[category] = CategoryComparison(
        category: category,
        period1Amount: p1,
        period2Amount: p2,
        difference: p1 - p2,
        percentChange: p2 > 0 ? ((p1 - p2) / p2 * 100) : (p1 > 0 ? 100 : 0),
      );
    }
    
    return PeriodComparison(
      period1Start: period1Start,
      period1End: period1End,
      period2Start: period2Start,
      period2End: period2End,
      period1Total: period1Total,
      period2Total: period2Total,
      difference: difference,
      percentChange: percentChange.toDouble(),
      period1Count: period1Expenses.length,
      period2Count: period2Expenses.length,
      categoryComparisons: categoryComparisons,
    );
  }

  /// Compare this month vs last month
  PeriodComparison compareToLastMonth(List<Expense> expenses) {
    final now = DateTime.now();
    final thisMonthStart = DateTime(now.year, now.month, 1);
    final thisMonthEnd = now;
    
    final lastMonthStart = DateTime(now.year, now.month - 1, 1);
    final lastMonthEnd = DateTime(now.year, now.month, 0); // Last day of previous month
    
    return comparePeriods(
      expenses,
      thisMonthStart, thisMonthEnd,
      lastMonthStart, lastMonthEnd,
    );
  }

  /// Compare this week vs last week
  PeriodComparison compareToLastWeek(List<Expense> expenses) {
    final now = DateTime.now();
    final weekday = now.weekday;
    
    // This week (Monday to today)
    final thisWeekStart = now.subtract(Duration(days: weekday - 1));
    final thisWeekEnd = now;
    
    // Last week (full week)
    final lastWeekStart = thisWeekStart.subtract(const Duration(days: 7));
    final lastWeekEnd = thisWeekStart.subtract(const Duration(days: 1));
    
    return comparePeriods(
      expenses,
      DateTime(thisWeekStart.year, thisWeekStart.month, thisWeekStart.day),
      DateTime(thisWeekEnd.year, thisWeekEnd.month, thisWeekEnd.day, 23, 59, 59),
      DateTime(lastWeekStart.year, lastWeekStart.month, lastWeekStart.day),
      DateTime(lastWeekEnd.year, lastWeekEnd.month, lastWeekEnd.day, 23, 59, 59),
    );
  }

  /// Compare same month last year
  PeriodComparison compareToSameMonthLastYear(List<Expense> expenses) {
    final now = DateTime.now();
    final thisMonthStart = DateTime(now.year, now.month, 1);
    final thisMonthEnd = now;
    
    final lastYearStart = DateTime(now.year - 1, now.month, 1);
    final lastYearEnd = DateTime(now.year - 1, now.month + 1, 0);
    
    return comparePeriods(
      expenses,
      thisMonthStart, thisMonthEnd,
      lastYearStart, lastYearEnd,
    );
  }

  /// Get daily spending comparison for a week
  List<DailyComparison> getDailyComparison(
    List<Expense> expenses,
    DateTime weekStart,
    DateTime previousWeekStart,
  ) {
    final comparisons = <DailyComparison>[];
    
    for (int i = 0; i < 7; i++) {
      final day1 = weekStart.add(Duration(days: i));
      final day2 = previousWeekStart.add(Duration(days: i));
      
      final day1Expenses = _getExpensesOnDay(expenses, day1);
      final day2Expenses = _getExpensesOnDay(expenses, day2);
      
      final day1Total = _calculateTotal(day1Expenses);
      final day2Total = _calculateTotal(day2Expenses);
      
      comparisons.add(DailyComparison(
        dayOfWeek: _getDayName(day1.weekday),
        currentAmount: day1Total,
        previousAmount: day2Total,
        currentDate: day1,
        previousDate: day2,
      ));
    }
    
    return comparisons;
  }

  /// Get category spending trend over months
  List<MonthlyTrend> getCategoryTrend(
    List<Expense> expenses,
    String category,
    int months,
  ) {
    final trends = <MonthlyTrend>[];
    final now = DateTime.now();
    
    for (int i = months - 1; i >= 0; i--) {
      final monthStart = DateTime(now.year, now.month - i, 1);
      final monthEnd = DateTime(now.year, now.month - i + 1, 0);
      
      final monthExpenses = _getExpensesInRange(expenses, monthStart, monthEnd)
          .where((e) => e.category.toLowerCase() == category.toLowerCase())
          .toList();
      
      trends.add(MonthlyTrend(
        month: monthStart,
        total: _calculateTotal(monthExpenses),
        count: monthExpenses.length,
      ));
    }
    
    return trends;
  }

  // Helper methods
  List<Expense> _getExpensesInRange(List<Expense> expenses, DateTime start, DateTime end) {
    return expenses.where((e) => 
      e.isDebit && 
      !e.isInactive &&
      !e.date.isBefore(start) && 
      !e.date.isAfter(end)
    ).toList();
  }

  List<Expense> _getExpensesOnDay(List<Expense> expenses, DateTime day) {
    return expenses.where((e) => 
      e.isDebit && 
      !e.isInactive &&
      e.date.year == day.year &&
      e.date.month == day.month &&
      e.date.day == day.day
    ).toList();
  }

  double _calculateTotal(List<Expense> expenses) {
    return expenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  Map<String, double> _groupByCategory(List<Expense> expenses) {
    final map = <String, double>{};
    for (final e in expenses) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }
}

/// Period comparison result
class PeriodComparison {
  final DateTime period1Start;
  final DateTime period1End;
  final DateTime period2Start;
  final DateTime period2End;
  final double period1Total;
  final double period2Total;
  final double difference;
  final double percentChange;
  final int period1Count;
  final int period2Count;
  final Map<String, CategoryComparison> categoryComparisons;

  PeriodComparison({
    required this.period1Start,
    required this.period1End,
    required this.period2Start,
    required this.period2End,
    required this.period1Total,
    required this.period2Total,
    required this.difference,
    required this.percentChange,
    required this.period1Count,
    required this.period2Count,
    required this.categoryComparisons,
  });

  bool get isSpendingMore => difference > 0;
  bool get isSpendingLess => difference < 0;
  
  String get trend {
    if (percentChange > 20) return 'significantly_up';
    if (percentChange > 5) return 'up';
    if (percentChange < -20) return 'significantly_down';
    if (percentChange < -5) return 'down';
    return 'stable';
  }
}

/// Category comparison
class CategoryComparison {
  final String category;
  final double period1Amount;
  final double period2Amount;
  final double difference;
  final double percentChange;

  CategoryComparison({
    required this.category,
    required this.period1Amount,
    required this.period2Amount,
    required this.difference,
    required this.percentChange,
  });

  bool get isIncreased => difference > 0;
  bool get isDecreased => difference < 0;
}

/// Daily comparison
class DailyComparison {
  final String dayOfWeek;
  final double currentAmount;
  final double previousAmount;
  final DateTime currentDate;
  final DateTime previousDate;

  DailyComparison({
    required this.dayOfWeek,
    required this.currentAmount,
    required this.previousAmount,
    required this.currentDate,
    required this.previousDate,
  });

  double get difference => currentAmount - previousAmount;
}

/// Monthly trend data
class MonthlyTrend {
  final DateTime month;
  final double total;
  final int count;

  MonthlyTrend({
    required this.month,
    required this.total,
    required this.count,
  });
  
  String get monthName {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month.month - 1];
  }
}
