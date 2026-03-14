import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../models/expense_model.dart';

class AIInsightsScreen extends StatefulWidget {
  const AIInsightsScreen({Key? key}) : super(key: key);

  @override
  State<AIInsightsScreen> createState() => _AIInsightsScreenState();
}

class _AIInsightsScreenState extends State<AIInsightsScreen> {
  bool _isGenerating = false;
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F0F1E) : const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : const Color(0xFF1F2937),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              'AI Insights',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.info_outline,
              color: isDark ? Colors.white60 : const Color(0xFF6B7280),
            ),
            onPressed: () => _showHelpDialog(context, isDark),
          ),
        ],
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, provider, _) {
          final insights = provider.getSpendingInsights();
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Card
                _buildSummaryCard(insights, isDark),
                const SizedBox(height: 20),
                
                // Category Breakdown
                _buildCategoryBreakdown(insights, isDark),
                const SizedBox(height: 20),
                
                // Spending Trend
                _buildSpendingTrend(insights, isDark),
                const SizedBox(height: 20),
                
                // Smart Recommendations
                _buildRecommendations(insights, provider, isDark),
                const SizedBox(height: 20),
                
                // Unusual Transactions
                _buildUnusualTransactions(insights, isDark),
                const SizedBox(height: 20),
                
                // Tips Section
                _buildTipsSection(isDark),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildSummaryCard(Map<String, dynamic> insights, bool isDark) {
    final thisMonthTotal = insights['thisMonthTotal'] as double? ?? 0;
    final lastMonthTotal = insights['lastMonthTotal'] as double? ?? 0;
    final trend = insights['trend'] as double? ?? 0;
    final dailyAverage = insights['dailyAverage'] as double? ?? 0;
    final transactionCount = insights['transactionCount'] as int? ?? 0;
    
    final isSpendingUp = trend > 0;
    final trendColor = isSpendingUp ? const Color(0xFFEF4444) : const Color(0xFF10B981);
    final trendIcon = isSpendingUp ? Icons.trending_up : Icons.trending_down;
    
    return Container(
      padding: const EdgeInsets.all(20),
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
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF667EEA).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.analytics_rounded,
                  color: Color(0xFF667EEA),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This Month\'s Summary',
                      style: TextStyle(
                        color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '₹${_formatAmount(thisMonthTotal)}',
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: trendColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(trendIcon, color: trendColor, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${trend.abs().toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: trendColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Stats Row
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF16162A) : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildMiniStat(
                    'Daily Average',
                    '₹${_formatAmount(dailyAverage)}',
                    Icons.calendar_today_rounded,
                    const Color(0xFF3B82F6),
                    isDark,
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                ),
                Expanded(
                  child: _buildMiniStat(
                    'Transactions',
                    '$transactionCount',
                    Icons.receipt_long_rounded,
                    const Color(0xFF8B5CF6),
                    isDark,
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                ),
                Expanded(
                  child: _buildMiniStat(
                    'Last Month',
                    '₹${_formatAmount(lastMonthTotal)}',
                    Icons.history_rounded,
                    const Color(0xFF10B981),
                    isDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1);
  }
  
  Widget _buildMiniStat(String label, String value, IconData icon, Color color, bool isDark) {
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
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
            fontSize: 10,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
  
  Widget _buildCategoryBreakdown(Map<String, dynamic> insights, bool isDark) {
    final categoryBreakdown = insights['categoryBreakdown'] as List<dynamic>? ?? [];
    final thisMonthTotal = insights['thisMonthTotal'] as double? ?? 0;
    
    if (categoryBreakdown.isEmpty) {
      return _buildEmptySection(
        'Category Breakdown',
        'No spending data available',
        Icons.pie_chart_outline_rounded,
        isDark,
      );
    }
    
    final categoryColors = {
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
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.pie_chart_rounded, color: Color(0xFF8B5CF6), size: 22),
              const SizedBox(width: 10),
              Text(
                'Category Breakdown',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          ...categoryBreakdown.take(5).map((cat) {
            final category = cat['category'] as String? ?? 'Other';
            final amount = cat['amount'] as double? ?? 0;
            final percentage = thisMonthTotal > 0 ? (amount / thisMonthTotal * 100) : 0.0;
            final color = categoryColors[category] ?? const Color(0xFF64748B);
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            category,
                            style: TextStyle(
                              color: isDark ? Colors.white70 : const Color(0xFF374151),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            '₹${_formatAmount(amount)}',
                            style: TextStyle(
                              color: isDark ? Colors.white : const Color(0xFF1F2937),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${percentage.toStringAsFixed(1)}%',
                              style: TextStyle(
                                color: color,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: color.withOpacity(0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms, duration: 500.ms).slideY(begin: 0.1);
  }
  
  Widget _buildSpendingTrend(Map<String, dynamic> insights, bool isDark) {
    final trend = insights['trend'] as double? ?? 0;
    final thisMonthTotal = insights['thisMonthTotal'] as double? ?? 0;
    final lastMonthTotal = insights['lastMonthTotal'] as double? ?? 0;
    
    final isUp = trend > 0;
    final trendColor = isUp ? const Color(0xFFEF4444) : const Color(0xFF10B981);
    final trendMessage = isUp 
        ? 'Your spending increased by ${trend.abs().toStringAsFixed(1)}% compared to last month.'
        : trend < 0 
            ? 'Great job! You spent ${trend.abs().toStringAsFixed(1)}% less than last month.'
            : 'Your spending is consistent with last month.';
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            trendColor.withOpacity(0.15),
            trendColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: trendColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isUp ? Icons.trending_up : Icons.trending_down,
                color: trendColor,
                size: 24,
              ),
              const SizedBox(width: 10),
              Text(
                'Spending Trend',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            trendMessage,
            style: TextStyle(
              color: isDark ? Colors.white70 : const Color(0xFF374151),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This Month',
                      style: TextStyle(
                        color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '₹${_formatAmount(thisMonthTotal)}',
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward,
                color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Last Month',
                      style: TextStyle(
                        color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '₹${_formatAmount(lastMonthTotal)}',
                      style: TextStyle(
                        color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 500.ms).slideY(begin: 0.1);
  }
  
  Widget _buildRecommendations(Map<String, dynamic> insights, ExpenseProvider provider, bool isDark) {
    final topCategory = insights['topCategory'] as String?;
    final topCategoryAmount = insights['topCategoryAmount'] as double? ?? 0;
    final dailyAverage = insights['dailyAverage'] as double? ?? 0;
    final trend = insights['trend'] as double? ?? 0;
    
    final recommendations = <Map<String, dynamic>>[];
    
    // Generate smart recommendations
    if (topCategory != null && topCategoryAmount > 0) {
      recommendations.add({
        'icon': Icons.restaurant_rounded,
        'color': const Color(0xFFF97316),
        'title': 'Top Spending: $topCategory',
        'message': 'You spent ₹${_formatAmount(topCategoryAmount)} on $topCategory this month. Consider setting a budget limit.',
      });
    }
    
    if (trend > 20) {
      recommendations.add({
        'icon': Icons.warning_amber_rounded,
        'color': const Color(0xFFEF4444),
        'title': 'Spending Alert',
        'message': 'Your spending is ${trend.toStringAsFixed(0)}% higher than last month. Review unnecessary expenses.',
      });
    }
    
    if (dailyAverage > 1000) {
      recommendations.add({
        'icon': Icons.calendar_today_rounded,
        'color': const Color(0xFF3B82F6),
        'title': 'Daily Spending',
        'message': 'You\'re spending ₹${_formatAmount(dailyAverage)} daily on average. Track high-value transactions.',
      });
    }
    
    // Add general tip
    recommendations.add({
      'icon': Icons.lightbulb_outline_rounded,
      'color': const Color(0xFF10B981),
      'title': 'Smart Tip',
      'message': 'Review your subscriptions regularly. Canceling unused services can save money.',
    });
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                'AI Recommendations',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          ...recommendations.map((rec) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (rec['color'] as Color).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    rec['icon'] as IconData,
                    color: rec['color'] as Color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rec['title'] as String,
                        style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF1F2937),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rec['message'] as String,
                        style: TextStyle(
                          color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )).toList(),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 500.ms).slideY(begin: 0.1);
  }
  
  Widget _buildUnusualTransactions(Map<String, dynamic> insights, bool isDark) {
    final unusual = insights['unusualTransactions'] as List<dynamic>? ?? [];
    
    if (unusual.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7).withOpacity(isDark ? 0.1 : 1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFF59E0B).withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flag_rounded, color: Color(0xFFF59E0B), size: 22),
              const SizedBox(width: 10),
              Text(
                'Unusual Transactions',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'These transactions are significantly higher than your average:',
            style: TextStyle(
              color: isDark ? Colors.white60 : const Color(0xFF6B7280),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          
          ...unusual.take(3).map((e) {
            final expense = e as Expense;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.receipt, color: Color(0xFFF59E0B), size: 16),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          expense.description,
                          style: TextStyle(
                            color: isDark ? Colors.white : const Color(0xFF1F2937),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          DateFormat('MMM d').format(expense.date),
                          style: TextStyle(
                            color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '₹${_formatAmount(expense.amount)}',
                    style: const TextStyle(
                      color: Color(0xFFF59E0B),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms, duration: 500.ms).slideY(begin: 0.1);
  }
  
  Widget _buildTipsSection(bool isDark) {
    final tips = [
      {
        'icon': Icons.savings_rounded,
        'title': 'Set Monthly Budgets',
        'desc': 'Create category-wise budgets to control spending.',
      },
      {
        'icon': Icons.repeat_rounded,
        'title': 'Track Recurring Expenses',
        'desc': 'Monitor subscriptions and regular bills.',
      },
      {
        'icon': Icons.edit_note_rounded,
        'title': 'Add Notes',
        'desc': 'Add reasons to expenses for better tracking.',
      },
    ];
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tips_and_updates_rounded, color: Color(0xFF10B981), size: 22),
              const SizedBox(width: 10),
              Text(
                'Quick Tips',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          ...tips.map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    tip['icon'] as IconData,
                    color: const Color(0xFF10B981),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tip['title'] as String,
                        style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF1F2937),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        tip['desc'] as String,
                        style: TextStyle(
                          color: isDark ? Colors.white54 : const Color(0xFF6B7280),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )).toList(),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms, duration: 500.ms).slideY(begin: 0.1);
  }
  
  Widget _buildEmptySection(String title, String message, IconData icon, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: isDark ? Colors.white24 : const Color(0xFFD1D5DB), size: 40),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              color: isDark ? Colors.white60 : const Color(0xFF6B7280),
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            message,
            style: TextStyle(
              color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
              fontSize: 13,
            ),
          ),
        ],
      ),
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
  
  void _showHelpDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E30) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              'About AI Insights',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHelpItem(
              '📊 Summary',
              'View your total spending, daily average, and transaction count.',
              isDark,
            ),
            _buildHelpItem(
              '📈 Trends',
              'Compare current month spending with previous month.',
              isDark,
            ),
            _buildHelpItem(
              '🎯 Categories',
              'See where your money goes with category breakdown.',
              isDark,
            ),
            _buildHelpItem(
              '💡 Recommendations',
              'Get personalized tips based on your spending patterns.',
              isDark,
            ),
            _buildHelpItem(
              '⚠️ Alerts',
              'Unusual transactions are flagged for review.',
              isDark,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it!', style: TextStyle(color: Color(0xFF667EEA))),
          ),
        ],
      ),
    );
  }
  
  Widget _buildHelpItem(String title, String desc, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1F2937),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: TextStyle(
              color: isDark ? Colors.white54 : const Color(0xFF6B7280),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
