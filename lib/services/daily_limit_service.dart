import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/daily_limit.dart';
import '../models/expense_model.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Service to manage daily spending limits
class DailyLimitService {
  static const String _key = 'daily_limit';
  late SharedPreferences _prefs;
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Get current daily limit settings
  DailyLimit? getDailyLimit() {
    final data = _prefs.getString(_key);
    if (data == null) return null;
    return DailyLimit.fromJson(jsonDecode(data));
  }

  /// Save daily limit settings
  Future<void> setDailyLimit(DailyLimit limit) async {
    await _prefs.setString(_key, jsonEncode(limit.toJson()));
  }

  /// Enable/disable daily limit
  Future<void> toggleDailyLimit(bool enabled) async {
    final current = getDailyLimit();
    if (current != null) {
      await setDailyLimit(current.copyWith(isEnabled: enabled));
    }
  }

  /// Update limit amount
  Future<void> updateLimitAmount(double amount) async {
    final current = getDailyLimit();
    if (current != null) {
      await setDailyLimit(current.copyWith(
        limit: amount,
        lastUpdated: DateTime.now(),
      ));
    } else {
      await setDailyLimit(DailyLimit(
        limit: amount,
        isEnabled: true,
        lastUpdated: DateTime.now(),
      ));
    }
  }

  /// Calculate today's spending from expenses
  double getTodaySpending(List<Expense> expenses) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    return expenses
        .where((e) => 
            e.isDebit && 
            !e.isInactive &&
            e.date.year == today.year &&
            e.date.month == today.month &&
            e.date.day == today.day)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  /// Get remaining budget for today
  double getRemainingBudget(List<Expense> expenses) {
    final limit = getDailyLimit();
    if (limit == null || !limit.isEnabled) return double.infinity;
    
    final spent = getTodaySpending(expenses);
    return limit.limit - spent;
  }

  /// Get spending percentage for today
  double getSpendingPercentage(List<Expense> expenses) {
    final limit = getDailyLimit();
    if (limit == null || !limit.isEnabled || limit.limit == 0) return 0;
    
    final spent = getTodaySpending(expenses);
    return (spent / limit.limit * 100).clamp(0, 200);
  }

  /// Check if over budget today
  bool isOverBudget(List<Expense> expenses) {
    final limit = getDailyLimit();
    if (limit == null || !limit.isEnabled) return false;
    
    return getTodaySpending(expenses) > limit.limit;
  }

  /// Check if approaching limit (80% or more)
  bool isApproachingLimit(List<Expense> expenses) {
    final percentage = getSpendingPercentage(expenses);
    return percentage >= 80 && percentage < 100;
  }

  /// Get status message for daily limit
  DailyLimitStatus getStatus(List<Expense> expenses) {
    final limit = getDailyLimit();
    if (limit == null || !limit.isEnabled) {
      return DailyLimitStatus(
        isEnabled: false,
        message: 'Daily limit not set',
        percentage: 0,
        color: DailyLimitStatusColor.neutral,
      );
    }

    final spent = getTodaySpending(expenses);
    final remaining = limit.limit - spent;
    final percentage = getSpendingPercentage(expenses);

    if (percentage >= 100) {
      return DailyLimitStatus(
        isEnabled: true,
        spent: spent,
        limit: limit.limit,
        remaining: remaining,
        percentage: percentage,
        message: 'Over budget by ₹${(spent - limit.limit).toStringAsFixed(0)}!',
        color: DailyLimitStatusColor.danger,
      );
    } else if (percentage >= 80) {
      return DailyLimitStatus(
        isEnabled: true,
        spent: spent,
        limit: limit.limit,
        remaining: remaining,
        percentage: percentage,
        message: 'Almost at limit! ₹${remaining.toStringAsFixed(0)} left',
        color: DailyLimitStatusColor.warning,
      );
    } else if (percentage >= 50) {
      return DailyLimitStatus(
        isEnabled: true,
        spent: spent,
        limit: limit.limit,
        remaining: remaining,
        percentage: percentage,
        message: '₹${remaining.toStringAsFixed(0)} remaining today',
        color: DailyLimitStatusColor.normal,
      );
    } else {
      return DailyLimitStatus(
        isEnabled: true,
        spent: spent,
        limit: limit.limit,
        remaining: remaining,
        percentage: percentage,
        message: '₹${remaining.toStringAsFixed(0)} remaining today',
        color: DailyLimitStatusColor.good,
      );
    }
  }

  /// Show notification when approaching or exceeding limit
  Future<void> checkAndNotify(List<Expense> expenses) async {
    final limit = getDailyLimit();
    if (limit == null || !limit.isEnabled) return;

    final percentage = getSpendingPercentage(expenses);
    final spent = getTodaySpending(expenses);

    if (percentage >= 100) {
      await _showNotification(
        'Daily Limit Exceeded! 🚨',
        'You\'ve spent ₹${spent.toStringAsFixed(0)} today (₹${(spent - limit.limit).toStringAsFixed(0)} over limit)',
        'daily_limit_exceeded',
      );
    } else if (percentage >= 80) {
      await _showNotification(
        'Approaching Daily Limit ⚠️',
        'You\'ve spent ${percentage.toStringAsFixed(0)}% of your daily limit. ₹${(limit.limit - spent).toStringAsFixed(0)} remaining.',
        'daily_limit_warning',
      );
    }
  }

  Future<void> _showNotification(String title, String body, String channelId) async {
    const androidDetails = AndroidNotificationDetails(
      'daily_limit_channel',
      'Daily Limit Alerts',
      channelDescription: 'Notifications for daily spending limit',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      channelId.hashCode,
      title,
      body,
      details,
    );
  }
}

/// Daily limit status for UI display
class DailyLimitStatus {
  final bool isEnabled;
  final double spent;
  final double limit;
  final double remaining;
  final double percentage;
  final String message;
  final DailyLimitStatusColor color;

  DailyLimitStatus({
    required this.isEnabled,
    this.spent = 0,
    this.limit = 0,
    this.remaining = 0,
    this.percentage = 0,
    required this.message,
    required this.color,
  });
}

enum DailyLimitStatusColor {
  good,    // Green - under 50%
  normal,  // Blue - 50-80%
  warning, // Orange - 80-100%
  danger,  // Red - over 100%
  neutral, // Grey - disabled
}
