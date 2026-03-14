import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../providers/expense_provider.dart';
import '../models/expense_model.dart';
import '../widgets/glass/glass_card.dart';
import '../widgets/glass/glass_chip.dart';
import '../widgets/glass/glass_app_bar.dart';

/// Spending comparison screen
class ComparisonScreen extends StatefulWidget {
  const ComparisonScreen({super.key});

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  ComparisonPeriod _selectedPeriod = ComparisonPeriod.week;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: GlassAppBar(
        title: 'Compare Spending',
        actions: [
          GlassAppBarAction(
            icon: Icons.info_outline_rounded,
            onPressed: _showInfoDialog,
          ),
        ],
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, provider, _) {
          final expenses = provider.allExpenses;
          final comparisonData = _calculateComparison(expenses);
          
          return Column(
            children: [
              // Period selector
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: ComparisonPeriod.values.map((period) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: period != ComparisonPeriod.year ? 8 : 0,
                        ),
                        child: GlassChip(
                          label: period.label,
                          isSelected: _selectedPeriod == period,
                          onTap: () => setState(() => _selectedPeriod = period),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ).animate().fadeIn(duration: 300.ms),
              
              // Comparison cards
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // Main comparison
                      _buildMainComparison(comparisonData, isDark),
                      
                      const SizedBox(height: 20),
                      
                      // Category comparison
                      _buildCategoryComparison(comparisonData, isDark),
                      
                      const SizedBox(height: 20),
                      
                      // Insights
                      _buildInsights(comparisonData, isDark),
                      
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMainComparison(ComparisonData data, bool isDark) {
    final difference = data.currentTotal - data.previousTotal;
    final percentChange = data.previousTotal > 0
        ? ((difference / data.previousTotal) * 100)
        : 0.0;
    final isIncrease = difference > 0;
    
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Headers
          Row(
            children: [
              Expanded(
                child: _buildPeriodHeader(
                  data.currentPeriodLabel,
                  true,
                  isDark,
                ),
              ),
              Container(
                width: 40,
                alignment: Alignment.center,
                child: Icon(
                  Icons.compare_arrows_rounded,
                  color: isDark
                      ? AppColors.darkTextTertiary
                      : AppColors.lightTextTertiary,
                  size: 24,
                ),
              ),
              Expanded(
                child: _buildPeriodHeader(
                  data.previousPeriodLabel,
                  false,
                  isDark,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Amounts
          Row(
            children: [
              Expanded(
                child: _buildAmountDisplay(
                  data.currentTotal,
                  isMain: true,
                  isDark: isDark,
                ),
              ),
              Container(
                width: 40,
              ),
              Expanded(
                child: _buildAmountDisplay(
                  data.previousTotal,
                  isMain: false,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Visual comparison bar
          _buildComparisonBar(data.currentTotal, data.previousTotal, isDark),
          
          const SizedBox(height: 20),
          
          // Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (isIncrease ? AppColors.danger : AppColors.success)
                  .withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isIncrease
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  color: isIncrease ? AppColors.danger : AppColors.success,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  '${isIncrease ? '+' : ''}${percentChange.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: isIncrease ? AppColors.danger : AppColors.success,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isIncrease ? 'more spent' : 'saved',
                  style: TextStyle(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildPeriodHeader(String label, bool isCurrent, bool isDark) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: (isCurrent ? AppColors.primary : AppColors.secondary)
                .withOpacity(0.15),
            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isCurrent ? AppColors.primary : AppColors.secondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmountDisplay(double amount, {required bool isMain, required bool isDark}) {
    return Column(
      children: [
        Text(
          '₹${_formatAmount(amount)}',
          style: TextStyle(
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
            fontSize: isMain ? 28 : 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildComparisonBar(double current, double previous, bool isDark) {
    final total = current + previous;
    final currentPercent = total > 0 ? current / total : 0.5;
    final previousPercent = total > 0 ? previous / total : 0.5;
    
    return Container(
      height: 24,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isDark
            ? Colors.white.withOpacity(0.05)
            : Colors.grey.shade200,
      ),
      child: Row(
        children: [
          // Current period
          Expanded(
            flex: (currentPercent * 100).round().clamp(1, 99),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: AppColors.primaryGradient,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          // Previous period
          Expanded(
            flex: (previousPercent * 100).round().clamp(1, 99),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.secondary.withOpacity(0.6),
                    AppColors.secondary.withOpacity(0.4),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryComparison(ComparisonData data, bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'By Category',
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...data.categoryComparison.entries.map((entry) {
            final category = entry.key;
            final comparison = entry.value;
            final difference = comparison['current']! - comparison['previous']!;
            final isIncrease = difference > 0;
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildCategoryRow(
                category,
                comparison['current']!,
                comparison['previous']!,
                isIncrease,
                isDark,
              ),
            );
          }),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildCategoryRow(
    String category,
    double current,
    double previous,
    bool isIncrease,
    bool isDark,
  ) {
    final percentChange = previous > 0
        ? (((current - previous) / previous) * 100).abs()
        : 100.0;
    
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.getCategoryColor(category).withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            _getCategoryIcon(category),
            color: AppColors.getCategoryColor(category),
            size: 18,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                category,
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    '₹${_formatAmount(current)}',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    ' vs ₹${_formatAmount(previous)}',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.lightTextTertiary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: (isIncrease ? AppColors.danger : AppColors.success)
                .withOpacity(0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isIncrease
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                color: isIncrease ? AppColors.danger : AppColors.success,
                size: 12,
              ),
              const SizedBox(width: 2),
              Text(
                '${percentChange.toStringAsFixed(0)}%',
                style: TextStyle(
                  color: isIncrease ? AppColors.danger : AppColors.success,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInsights(ComparisonData data, bool isDark) {
    final insights = _generateInsights(data);
    
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_rounded,
                color: AppColors.warning,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                'Insights',
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...insights.map((insight) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      color: insight.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      insight.text,
                      style: TextStyle(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 400.ms).slideY(begin: 0.1);
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Comparison'),
        content: const Text(
          'Compare your spending between different time periods to '
          'understand your financial habits better.\n\n'
          'Use this to identify areas where you can save more money.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  ComparisonData _calculateComparison(List<Expense> expenses) {
    final now = DateTime.now();
    DateTime currentStart, currentEnd, previousStart, previousEnd;
    String currentLabel, previousLabel;
    
    switch (_selectedPeriod) {
      case ComparisonPeriod.week:
        currentStart = now.subtract(Duration(days: now.weekday - 1));
        currentEnd = now;
        previousStart = currentStart.subtract(const Duration(days: 7));
        previousEnd = currentStart.subtract(const Duration(days: 1));
        currentLabel = 'This Week';
        previousLabel = 'Last Week';
        break;
      case ComparisonPeriod.month:
        currentStart = DateTime(now.year, now.month, 1);
        currentEnd = now;
        previousStart = DateTime(now.year, now.month - 1, 1);
        previousEnd = currentStart.subtract(const Duration(days: 1));
        currentLabel = DateFormat('MMM').format(now);
        previousLabel = DateFormat('MMM').format(previousStart);
        break;
      case ComparisonPeriod.year:
        currentStart = DateTime(now.year, 1, 1);
        currentEnd = now;
        previousStart = DateTime(now.year - 1, 1, 1);
        previousEnd = DateTime(now.year - 1, 12, 31);
        currentLabel = now.year.toString();
        previousLabel = (now.year - 1).toString();
        break;
    }
    
    final currentExpenses = expenses.where((e) =>
        e.isDebit &&
        !e.isInactive &&
        e.date.isAfter(currentStart.subtract(const Duration(days: 1))) &&
        e.date.isBefore(currentEnd.add(const Duration(days: 1))));
    
    final previousExpenses = expenses.where((e) =>
        e.isDebit &&
        !e.isInactive &&
        e.date.isAfter(previousStart.subtract(const Duration(days: 1))) &&
        e.date.isBefore(previousEnd.add(const Duration(days: 1))));
    
    final currentTotal = currentExpenses.fold(0.0, (sum, e) => sum + e.amount);
    final previousTotal = previousExpenses.fold(0.0, (sum, e) => sum + e.amount);
    
    // Calculate by category
    final categoryComparison = <String, Map<String, double>>{};
    
    for (var expense in currentExpenses) {
      categoryComparison.putIfAbsent(expense.category, () => {'current': 0.0, 'previous': 0.0});
      categoryComparison[expense.category]!['current'] =
          (categoryComparison[expense.category]!['current'] ?? 0) + expense.amount;
    }
    
    for (var expense in previousExpenses) {
      categoryComparison.putIfAbsent(expense.category, () => {'current': 0.0, 'previous': 0.0});
      categoryComparison[expense.category]!['previous'] =
          (categoryComparison[expense.category]!['previous'] ?? 0) + expense.amount;
    }
    
    // Sort by current amount
    final sortedCategories = categoryComparison.entries.toList()
      ..sort((a, b) => b.value['current']!.compareTo(a.value['current']!));
    
    return ComparisonData(
      currentTotal: currentTotal,
      previousTotal: previousTotal,
      currentPeriodLabel: currentLabel,
      previousPeriodLabel: previousLabel,
      categoryComparison: Map.fromEntries(sortedCategories.take(5)),
    );
  }

  List<Insight> _generateInsights(ComparisonData data) {
    final insights = <Insight>[];
    final difference = data.currentTotal - data.previousTotal;
    
    if (difference > 0) {
      insights.add(Insight(
        text: 'You\'re spending more this period. Consider reviewing your expenses.',
        color: AppColors.warning,
      ));
    } else if (difference < 0) {
      insights.add(Insight(
        text: 'Great job! You\'re saving money compared to last period.',
        color: AppColors.success,
      ));
    }
    
    // Find biggest increase
    double maxIncrease = 0;
    String? maxIncreaseCategory;
    
    for (var entry in data.categoryComparison.entries) {
      final increase = entry.value['current']! - entry.value['previous']!;
      if (increase > maxIncrease) {
        maxIncrease = increase;
        maxIncreaseCategory = entry.key;
      }
    }
    
    if (maxIncreaseCategory != null && maxIncrease > 0) {
      insights.add(Insight(
        text: '$maxIncreaseCategory spending increased the most (+₹${_formatAmount(maxIncrease)}).',
        color: AppColors.danger,
      ));
    }
    
    // Find biggest decrease
    double maxDecrease = 0;
    String? maxDecreaseCategory;
    
    for (var entry in data.categoryComparison.entries) {
      final decrease = entry.value['previous']! - entry.value['current']!;
      if (decrease > maxDecrease) {
        maxDecrease = decrease;
        maxDecreaseCategory = entry.key;
      }
    }
    
    if (maxDecreaseCategory != null && maxDecrease > 0) {
      insights.add(Insight(
        text: 'You saved most on $maxDecreaseCategory (-₹${_formatAmount(maxDecrease)}).',
        color: AppColors.success,
      ));
    }
    
    if (insights.isEmpty) {
      insights.add(Insight(
        text: 'Add more transactions to see detailed insights.',
        color: AppColors.info,
      ));
    }
    
    return insights;
  }

  String _formatAmount(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
      case 'food & dining':
        return Icons.restaurant_rounded;
      case 'transport':
      case 'transportation':
        return Icons.directions_car_rounded;
      case 'shopping':
        return Icons.shopping_bag_rounded;
      case 'entertainment':
        return Icons.movie_rounded;
      case 'bills':
      case 'utilities':
        return Icons.receipt_rounded;
      default:
        return Icons.payments_rounded;
    }
  }
}

enum ComparisonPeriod {
  week('Week'),
  month('Month'),
  year('Year');

  final String label;
  const ComparisonPeriod(this.label);
}

class ComparisonData {
  final double currentTotal;
  final double previousTotal;
  final String currentPeriodLabel;
  final String previousPeriodLabel;
  final Map<String, Map<String, double>> categoryComparison;

  ComparisonData({
    required this.currentTotal,
    required this.previousTotal,
    required this.currentPeriodLabel,
    required this.previousPeriodLabel,
    required this.categoryComparison,
  });
}

class Insight {
  final String text;
  final Color color;

  Insight({required this.text, required this.color});
}
