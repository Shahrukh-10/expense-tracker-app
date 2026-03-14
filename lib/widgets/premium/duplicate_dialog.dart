import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../glass/glass_button.dart';

/// Premium duplicate detection dialog with glass effect
class DuplicateDialog extends StatelessWidget {
  final DuplicateExpenseInfo newExpense;
  final DuplicateExpenseInfo existingExpense;
  final VoidCallback onAddAnyway;
  final VoidCallback onCancel;

  const DuplicateDialog({
    super.key,
    required this.newExpense,
    required this.existingExpense,
    required this.onAddAnyway,
    required this.onCancel,
  });

  static Future<bool?> show({
    required BuildContext context,
    required DuplicateExpenseInfo newExpense,
    required DuplicateExpenseInfo existingExpense,
  }) {
    HapticFeedback.mediumImpact();
    
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (context) => DuplicateDialog(
        newExpense: newExpense,
        existingExpense: existingExpense,
        onAddAnyway: () => Navigator.pop(context, true),
        onCancel: () => Navigator.pop(context, false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radius2XL),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurface.withOpacity(0.95)
                  : AppColors.lightSurface.withOpacity(0.95),
              borderRadius: BorderRadius.circular(AppTheme.radius2XL),
              border: Border.all(
                color: AppColors.warning.withOpacity(0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.warning.withOpacity(0.2),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Warning icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.warning_rounded,
                    color: AppColors.warning,
                    size: 32,
                  ),
                ).animate()
                    .scale(begin: const Offset(0.5, 0.5), curve: Curves.elasticOut, duration: 500.ms)
                    .fadeIn(),
                
                const SizedBox(height: 20),
                
                // Title
                Text(
                  'Possible Duplicate',
                  style: TextStyle(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
                
                const SizedBox(height: 8),
                
                Text(
                  'This transaction looks similar to an existing one',
                  style: TextStyle(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.2),
                
                const SizedBox(height: 24),
                
                // Comparison
                Row(
                  children: [
                    // New expense
                    Expanded(
                      child: _buildExpenseCard(
                        'New',
                        newExpense,
                        isDark,
                        isNew: true,
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    // Existing expense
                    Expanded(
                      child: _buildExpenseCard(
                        'Existing',
                        existingExpense,
                        isDark,
                        isNew: false,
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                
                const SizedBox(height: 24),
                
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: onCancel,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GlassButton(
                        text: 'Add Anyway',
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          onAddAnyway();
                        },
                        gradientColors: AppColors.warningGradient,
                        size: GlassButtonSize.medium,
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 300.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpenseCard(
    String label,
    DuplicateExpenseInfo expense,
    bool isDark, {
    required bool isNew,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.05)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(
          color: isNew
              ? AppColors.warning.withOpacity(0.3)
              : (isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.grey.shade300),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isNew
                  ? AppColors.warning.withOpacity(0.15)
                  : (isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.grey.shade200),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: isNew
                    ? AppColors.warning
                    : (isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.lightTextTertiary),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          
          const SizedBox(height: 10),
          
          // Amount
          Text(
            '₹${expense.amount.toStringAsFixed(0)}',
            style: TextStyle(
              color: AppColors.danger,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 6),
          
          // Description
          Text(
            expense.description,
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          
          const SizedBox(height: 6),
          
          // Date/Time
          Text(
            DateFormat('MMM d, h:mm a').format(expense.dateTime),
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.lightTextTertiary,
              fontSize: 11,
            ),
          ),
          
          // Category
          if (expense.category != null) ...[
            const SizedBox(height: 4),
            Text(
              expense.category!,
              style: TextStyle(
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.lightTextTertiary,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Duplicate expense info model
class DuplicateExpenseInfo {
  final double amount;
  final String description;
  final DateTime dateTime;
  final String? category;
  final String? source;

  const DuplicateExpenseInfo({
    required this.amount,
    required this.description,
    required this.dateTime,
    this.category,
    this.source,
  });

  factory DuplicateExpenseInfo.fromExpense(dynamic expense) {
    return DuplicateExpenseInfo(
      amount: expense.amount,
      description: expense.description,
      dateTime: expense.date,
      category: expense.category,
      source: expense.bankName,
    );
  }
}
