import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../services/daily_limit_service.dart';
import '../providers/expense_provider.dart';

/// Widget to display daily spending limit progress on home screen
class DailyLimitProgress extends StatelessWidget {
  const DailyLimitProgress({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        try {
          final dailyLimitService = context.read<DailyLimitService>();
          final status = dailyLimitService.getStatus(provider.allExpenses);
          
          if (!status.isEnabled) {
            return const SizedBox.shrink();
          }
          
          return _buildProgressCard(context, status, isDark);
        } catch (e) {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildProgressCard(BuildContext context, DailyLimitStatus status, bool isDark) {
    final color = _getStatusColor(status.color);
    final percentage = status.percentage.clamp(0, 100) / 100;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark 
              ? [const Color(0xFF1E1E30), const Color(0xFF252540)]
              : [Colors.white, const Color(0xFFFAFAFA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(isDark ? 0.2 : 0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _getStatusIcon(status.color),
                      color: color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Today\'s Budget',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : const Color(0xFF1E293B),
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        Text(
                          status.message,
                          style: TextStyle(
                            fontSize: 12,
                            color: color,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Percentage badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Text(
                  '${status.percentage.toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Progress bar
          Stack(
            children: [
              // Background track
              Container(
                height: 10,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              // Progress fill
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                height: 10,
                width: MediaQuery.of(context).size.width * 0.8 * percentage,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.4),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Spent / Limit row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildAmountLabel(
                'Spent',
                '₹${_formatAmount(status.spent)}',
                const Color(0xFFEF4444),
                isDark,
              ),
              _buildAmountLabel(
                'Limit',
                '₹${_formatAmount(status.limit)}',
                const Color(0xFF6366F1),
                isDark,
              ),
              _buildAmountLabel(
                status.remaining >= 0 ? 'Remaining' : 'Over',
                '₹${_formatAmount(status.remaining.abs())}',
                status.remaining >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                isDark,
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2);
  }

  Widget _buildAmountLabel(String label, String amount, Color color, bool isDark) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? const Color(0xFF64748B) : Colors.grey.shade500,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        const SizedBox(height: 2),
        Text(
          amount,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ],
    );
  }

  Color _getStatusColor(DailyLimitStatusColor statusColor) {
    switch (statusColor) {
      case DailyLimitStatusColor.good:
        return const Color(0xFF10B981); // Green
      case DailyLimitStatusColor.normal:
        return const Color(0xFF3B82F6); // Blue
      case DailyLimitStatusColor.warning:
        return const Color(0xFFF59E0B); // Orange
      case DailyLimitStatusColor.danger:
        return const Color(0xFFEF4444); // Red
      case DailyLimitStatusColor.neutral:
        return const Color(0xFF6B7280); // Grey
    }
  }

  IconData _getStatusIcon(DailyLimitStatusColor statusColor) {
    switch (statusColor) {
      case DailyLimitStatusColor.good:
        return Icons.check_circle_rounded;
      case DailyLimitStatusColor.normal:
        return Icons.trending_flat_rounded;
      case DailyLimitStatusColor.warning:
        return Icons.warning_rounded;
      case DailyLimitStatusColor.danger:
        return Icons.error_rounded;
      case DailyLimitStatusColor.neutral:
        return Icons.remove_circle_outline_rounded;
    }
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

/// Compact version for use in balance card
class DailyLimitCompact extends StatelessWidget {
  const DailyLimitCompact({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        try {
          final dailyLimitService = context.read<DailyLimitService>();
          final status = dailyLimitService.getStatus(provider.allExpenses);
          
          if (!status.isEnabled) {
            return const SizedBox.shrink();
          }
          
          final color = _getStatusColor(status.color);
          final percentage = status.percentage.clamp(0, 100) / 100;
          
          return Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(isDark ? 0.1 : 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  _getStatusIcon(status.color),
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Daily Budget',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          Text(
                            '${status.percentage.toStringAsFixed(0)}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: percentage,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            status.percentage >= 100 
                                ? const Color(0xFFEF4444)
                                : Colors.white,
                          ),
                          minHeight: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        } catch (e) {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Color _getStatusColor(DailyLimitStatusColor statusColor) {
    switch (statusColor) {
      case DailyLimitStatusColor.good:
        return const Color(0xFF10B981);
      case DailyLimitStatusColor.normal:
        return const Color(0xFF3B82F6);
      case DailyLimitStatusColor.warning:
        return const Color(0xFFF59E0B);
      case DailyLimitStatusColor.danger:
        return const Color(0xFFEF4444);
      case DailyLimitStatusColor.neutral:
        return const Color(0xFF6B7280);
    }
  }

  IconData _getStatusIcon(DailyLimitStatusColor statusColor) {
    switch (statusColor) {
      case DailyLimitStatusColor.good:
        return Icons.check_circle_rounded;
      case DailyLimitStatusColor.normal:
        return Icons.trending_flat_rounded;
      case DailyLimitStatusColor.warning:
        return Icons.warning_rounded;
      case DailyLimitStatusColor.danger:
        return Icons.error_rounded;
      case DailyLimitStatusColor.neutral:
        return Icons.remove_circle_outline_rounded;
    }
  }
}
