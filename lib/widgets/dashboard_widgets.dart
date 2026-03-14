import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/expense_model.dart';

/// Spending Trend Mini-Chart Widget
class SpendingTrendMiniWidget extends StatelessWidget {
  final List<Expense> expenses;
  final bool isDark;
  
  const SpendingTrendMiniWidget({
    Key? key,
    required this.expenses,
    required this.isDark,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    final weekData = _getLastWeekData();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF1E1E30), const Color(0xFF252540)]
              : [Colors.white, const Color(0xFFF8F9FC)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.trending_up_rounded,
                        color: Color(0xFF3B82F6),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        'This Week',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : const Color(0xFF374151),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _formatCurrency(_getTotalSpent(weekData)),
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Description text
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Daily spending for the last 7 days',
              style: TextStyle(
                color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                fontSize: 10,
              ),
            ),
          ),
          SizedBox(
            height: 70,
            child: weekData.isEmpty || weekData.every((d) => d == 0)
                ? Center(
                    child: Text(
                      'No spending data',
                      style: TextStyle(
                        color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                        fontSize: 12,
                      ),
                    ),
                  )
                : BarChart(
                    BarChartData(
                      barGroups: _buildBarGroups(weekData),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) => Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                _getDayLabel(value.toInt()),
                                style: TextStyle(
                                  color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      barTouchData: BarTouchData(enabled: false),
                    ),
                  ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1);
  }
  
  List<double> _getLastWeekData() {
    final now = DateTime.now();
    final weekData = List<double>.filled(7, 0);
    
    for (var expense in expenses) {
      if (expense.isDebit && !expense.isInactive) {
        final daysAgo = now.difference(expense.date).inDays;
        if (daysAgo >= 0 && daysAgo < 7) {
          weekData[6 - daysAgo] += expense.amount;
        }
      }
    }
    
    return weekData;
  }
  
  double _getTotalSpent(List<double> data) {
    return data.fold(0, (sum, d) => sum + d);
  }
  
  List<BarChartGroupData> _buildBarGroups(List<double> data) {
    final maxVal = data.reduce((a, b) => a > b ? a : b);
    
    return List.generate(7, (i) {
      final isToday = i == 6;
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: maxVal > 0 ? (data[i] / maxVal) * 60 : 0,
            color: isToday 
                ? const Color(0xFF3B82F6)
                : const Color(0xFF3B82F6).withOpacity(0.4),
            width: 20,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      );
    });
  }
  
  String _getDayLabel(int index) {
    final now = DateTime.now();
    final day = now.subtract(Duration(days: 6 - index));
    return DateFormat('E').format(day).substring(0, 1);
  }
  
  String _formatCurrency(double amount) {
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '₹${amount.toStringAsFixed(0)}';
  }
}

/// Top Categories Widget
class TopCategoriesWidget extends StatelessWidget {
  final List<Expense> expenses;
  final bool isDark;
  
  const TopCategoriesWidget({
    Key? key,
    required this.expenses,
    required this.isDark,
  }) : super(key: key);
  
  static final _categoryColors = {
    'Food': const Color(0xFFF97316),
    'Transport': const Color(0xFF3B82F6),
    'Shopping': const Color(0xFF8B5CF6),
    'Entertainment': const Color(0xFFEC4899),
    'Bills': const Color(0xFF14B8A6),
    'Medical': const Color(0xFFEF4444),
    'Education': const Color(0xFF6366F1),
    'Groceries': const Color(0xFF84CC16),
    'Travel': const Color(0xFFF59E0B),
    'Investment': const Color(0xFF10B981),
  };
  
  @override
  Widget build(BuildContext context) {
    final categories = _getTopCategories();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF1E1E30), const Color(0xFF252540)]
              : [Colors.white, const Color(0xFFF8F9FC)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.pie_chart_rounded,
                  color: Color(0xFF8B5CF6),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Top Categories',
                style: TextStyle(
                  color: isDark ? Colors.white70 : const Color(0xFF374151),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (categories.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'No spending data',
                  style: TextStyle(
                    color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                    fontSize: 12,
                  ),
                ),
              ),
            )
          else
            ...categories.take(3).map((cat) => _buildCategoryRow(cat, categories)).toList(),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1);
  }
  
  List<Map<String, dynamic>> _getTopCategories() {
    final now = DateTime.now();
    final categoryTotals = <String, double>{};
    
    for (var expense in expenses) {
      if (expense.isDebit && 
          !expense.isInactive &&
          expense.date.month == now.month &&
          expense.date.year == now.year) {
        categoryTotals[expense.category] = 
            (categoryTotals[expense.category] ?? 0) + expense.amount;
      }
    }
    
    final sorted = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final total = sorted.fold<double>(0, (sum, e) => sum + e.value);
    
    return sorted.map((e) => {
      'category': e.key,
      'amount': e.value,
      'percentage': total > 0 ? (e.value / total * 100) : 0.0,
    }).toList();
  }
  
  Widget _buildCategoryRow(Map<String, dynamic> cat, List<Map<String, dynamic>> allCats) {
    final category = cat['category'] as String;
    final amount = cat['amount'] as double;
    final percentage = cat['percentage'] as double;
    final color = _categoryColors[category] ?? const Color(0xFF64748B);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      category,
                      style: TextStyle(
                        color: isDark ? Colors.white70 : const Color(0xFF374151),
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      _formatCurrency(amount),
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percentage / 100,
                    backgroundColor: color.withOpacity(0.15),
                    valueColor: AlwaysStoppedAnimation(color),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  String _formatCurrency(double amount) {
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '₹${amount.toStringAsFixed(0)}';
  }
}

/// Budget Alert Widget
class BudgetAlertWidget extends StatelessWidget {
  final double totalBudget;
  final double totalSpent;
  final bool isDark;
  final VoidCallback? onTap;
  
  const BudgetAlertWidget({
    Key? key,
    required this.totalBudget,
    required this.totalSpent,
    required this.isDark,
    this.onTap,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    final percentage = totalBudget > 0 ? (totalSpent / totalBudget * 100) : 0.0;
    final isOverBudget = percentage > 100;
    final isNearBudget = percentage >= 80 && percentage <= 100;
    
    final color = isOverBudget 
        ? const Color(0xFFEF4444)
        : isNearBudget 
            ? const Color(0xFFF59E0B)
            : const Color(0xFF10B981);
    
    final statusText = isOverBudget 
        ? 'Over Budget!'
        : isNearBudget 
            ? 'Almost There'
            : 'On Track';
    
    final statusIcon = isOverBudget 
        ? Icons.warning_rounded
        : isNearBudget 
            ? Icons.info_rounded
            : Icons.check_circle_rounded;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.15),
              color.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(statusIcon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Budget: ',
                        style: TextStyle(
                          color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        statusText,
                        style: TextStyle(
                          color: color,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (percentage / 100).clamp(0, 1),
                            backgroundColor: color.withOpacity(0.2),
                            valueColor: AlwaysStoppedAnimation(color),
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${percentage.toStringAsFixed(0)}%',
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${_formatAmount(totalSpent)} / ₹${_formatAmount(totalBudget)}',
                    style: TextStyle(
                      color: isDark ? Colors.white54 : const Color(0xFF6B7280),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }
  
  String _formatAmount(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }
}

/// Quick Stats Row Widget
class QuickStatsRow extends StatelessWidget {
  final double todaySpent;
  final int transactionCount;
  final double avgDaily;
  final bool isDark;
  
  const QuickStatsRow({
    Key? key,
    required this.todaySpent,
    required this.transactionCount,
    required this.avgDaily,
    required this.isDark,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              'Today',
              '₹${_formatAmount(todaySpent)}',
              Icons.today_rounded,
              const Color(0xFF3B82F6),
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
          ),
          Expanded(
            child: _buildStatItem(
              'Transactions',
              '$transactionCount',
              Icons.receipt_rounded,
              const Color(0xFF8B5CF6),
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
          ),
          Expanded(
            child: _buildStatItem(
              'Daily Avg',
              '₹${_formatAmount(avgDaily)}',
              Icons.analytics_rounded,
              const Color(0xFF10B981),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
  
  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF1F2937),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
            fontSize: 10,
          ),
        ),
      ],
    );
  }
  
  String _formatAmount(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }
}
