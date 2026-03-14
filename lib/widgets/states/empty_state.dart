import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../glass/glass_button.dart';

/// Beautiful empty state widget
class EmptyState extends StatelessWidget {
  final String title;
  final String? description;
  final IconData? icon;
  final String? iconEmoji;
  final String? actionText;
  final VoidCallback? onAction;
  final EmptyStateType type;
  final Widget? customIcon;

  const EmptyState({
    super.key,
    required this.title,
    this.description,
    this.icon,
    this.iconEmoji,
    this.actionText,
    this.onAction,
    this.type = EmptyStateType.general,
    this.customIcon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon/Illustration
            if (customIcon != null)
              customIcon!
            else
              _buildIcon(isDark).animate()
                  .scale(duration: 600.ms, curve: Curves.elasticOut)
                  .fadeIn(duration: 400.ms),
            
            const SizedBox(height: 28),
            
            // Title
            Text(
              title,
              style: TextStyle(
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ).animate(delay: 100.ms).fadeIn(duration: 400.ms).slideY(begin: 0.2),
            
            // Description
            if (description != null) ...[
              const SizedBox(height: 12),
              Text(
                description!,
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(begin: 0.2),
            ],
            
            // Action button
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: 28),
              GlassButton(
                text: actionText!,
                onPressed: onAction,
                leadingIcon: _getActionIcon(),
              ).animate(delay: 300.ms).fadeIn(duration: 400.ms).scale(begin: const Offset(0.9, 0.9)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(bool isDark) {
    if (iconEmoji != null) {
      return Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: _getTypeColor().withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            iconEmoji!,
            style: const TextStyle(fontSize: 48),
          ),
        ),
      );
    }
    
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _getTypeColor().withOpacity(0.2),
            _getTypeColor().withOpacity(0.1),
          ],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _getTypeColor().withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: -5,
          ),
        ],
      ),
      child: Icon(
        icon ?? _getTypeIcon(),
        color: _getTypeColor(),
        size: 48,
      ),
    );
  }

  IconData _getTypeIcon() {
    switch (type) {
      case EmptyStateType.transactions:
        return Icons.receipt_long_outlined;
      case EmptyStateType.search:
        return Icons.search_off_rounded;
      case EmptyStateType.notifications:
        return Icons.notifications_off_outlined;
      case EmptyStateType.budget:
        return Icons.account_balance_wallet_outlined;
      case EmptyStateType.calendar:
        return Icons.event_busy_outlined;
      case EmptyStateType.error:
        return Icons.error_outline_rounded;
      case EmptyStateType.offline:
        return Icons.wifi_off_rounded;
      case EmptyStateType.general:
      default:
        return Icons.inbox_outlined;
    }
  }

  Color _getTypeColor() {
    switch (type) {
      case EmptyStateType.error:
        return AppColors.danger;
      case EmptyStateType.offline:
        return AppColors.warning;
      case EmptyStateType.budget:
        return AppColors.success;
      case EmptyStateType.search:
        return AppColors.info;
      default:
        return AppColors.primary;
    }
  }

  IconData? _getActionIcon() {
    switch (type) {
      case EmptyStateType.transactions:
        return Icons.add_rounded;
      case EmptyStateType.search:
        return Icons.search_rounded;
      case EmptyStateType.budget:
        return Icons.add_rounded;
      case EmptyStateType.offline:
        return Icons.refresh_rounded;
      default:
        return null;
    }
  }
}

enum EmptyStateType {
  general,
  transactions,
  search,
  notifications,
  budget,
  calendar,
  error,
  offline,
}

/// No transactions empty state
class NoTransactionsEmptyState extends StatelessWidget {
  final VoidCallback? onAddTransaction;

  const NoTransactionsEmptyState({
    super.key,
    this.onAddTransaction,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'No Transactions Yet',
      description: 'Start tracking your expenses by adding your first transaction. It\'s easy and quick!',
      iconEmoji: '💰',
      type: EmptyStateType.transactions,
      actionText: 'Add Transaction',
      onAction: onAddTransaction,
    );
  }
}

/// Search empty state
class SearchEmptyState extends StatelessWidget {
  final String query;
  final VoidCallback? onClearSearch;

  const SearchEmptyState({
    super.key,
    required this.query,
    this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'No Results Found',
      description: 'We couldn\'t find any transactions matching "$query". Try a different search term.',
      iconEmoji: '🔍',
      type: EmptyStateType.search,
      actionText: onClearSearch != null ? 'Clear Search' : null,
      onAction: onClearSearch,
    );
  }
}

/// No budget empty state
class NoBudgetEmptyState extends StatelessWidget {
  final VoidCallback? onSetBudget;

  const NoBudgetEmptyState({
    super.key,
    this.onSetBudget,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'No Budget Set',
      description: 'Set a daily or monthly budget to track your spending and save more!',
      iconEmoji: '📊',
      type: EmptyStateType.budget,
      actionText: 'Set Budget',
      onAction: onSetBudget,
    );
  }
}

/// Offline empty state
class OfflineEmptyState extends StatelessWidget {
  final VoidCallback? onRetry;

  const OfflineEmptyState({
    super.key,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'You\'re Offline',
      description: 'Please check your internet connection and try again.',
      iconEmoji: '📡',
      type: EmptyStateType.offline,
      actionText: 'Retry',
      onAction: onRetry,
    );
  }
}

/// Calendar day empty state (compact)
class CalendarDayEmptyState extends StatelessWidget {
  final String date;
  
  const CalendarDayEmptyState({
    super.key,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy_outlined,
            size: 48,
            color: isDark
                ? Colors.white24
                : Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No transactions',
            style: TextStyle(
              color: isDark
                  ? Colors.white38
                  : Colors.grey.shade500,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: TextStyle(
              color: isDark
                  ? Colors.white24
                  : Colors.grey.shade400,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

/// Generic placeholder for coming soon features
class ComingSoonEmptyState extends StatelessWidget {
  final String feature;

  const ComingSoonEmptyState({
    super.key,
    required this.feature,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'Coming Soon!',
      description: '$feature is currently under development. Stay tuned for updates!',
      iconEmoji: '🚀',
      type: EmptyStateType.general,
    );
  }
}
