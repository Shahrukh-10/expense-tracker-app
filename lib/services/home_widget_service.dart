import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import '../models/expense_model.dart';
import 'storage_service.dart';
import 'daily_limit_service.dart';
import 'streak_service.dart';

/// Service to manage home screen widgets
/// Supports 5 widget types:
/// 1. Quick Add (2x1) - Tap to add expense
/// 2. Today's Summary (2x2) - Today's spending + daily limit progress
/// 3. Weekly Overview (4x2) - Mini bar chart + week total
/// 4. Streak Widget (2x1) - Current streak with fire glow
/// 5. Quick Stats (2x2) - Today/Week/Month totals
class HomeWidgetService {
  static const String _appGroupId = 'group.com.expense.tracker.ai';
  static const String _androidWidgetName = 'ExpenseWidgetProvider';
  static const String _iOSWidgetName = 'ExpenseWidget';

  // Widget data keys
  static const String keyTodaySpent = 'today_spent';
  static const String keyTodayLimit = 'today_limit';
  static const String keyTodayProgress = 'today_progress';
  static const String keyWeekSpent = 'week_spent';
  static const String keyWeekData = 'week_data';
  static const String keyMonthSpent = 'month_spent';
  static const String keyCurrentStreak = 'current_streak';
  static const String keyLongestStreak = 'longest_streak';
  static const String keyLastUpdated = 'last_updated';
  static const String keyThemeMode = 'theme_mode';

  /// Initialize home widget
  static Future<void> initialize() async {
    try {
      await HomeWidget.setAppGroupId(_appGroupId);
      // Register callback for widget clicks
      HomeWidget.registerBackgroundCallback(_backgroundCallback);
    } catch (e) {
      debugPrint('HomeWidgetService: Initialize error - $e');
    }
  }

  /// Background callback for widget interactions
  static Future<void> _backgroundCallback(Uri? uri) async {
    if (uri == null) return;
    
    switch (uri.host) {
      case 'add_expense':
        // Launch app to add expense screen
        debugPrint('Widget: Add expense clicked');
        break;
      case 'view_details':
        // Launch app to home screen
        debugPrint('Widget: View details clicked');
        break;
      case 'refresh':
        // Refresh widget data
        await updateAllWidgets();
        break;
    }
  }

  /// Update all widget data
  static Future<void> updateAllWidgets() async {
    try {
      final storageService = StorageService();
      await storageService.init();
      final expenses = await storageService.loadExpenses();
      
      // Calculate today's spending
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final todayExpenses = expenses.where((e) => 
        e.isDebit && 
        e.date.year == today.year && 
        e.date.month == today.month && 
        e.date.day == today.day
      ).toList();
      final todaySpent = todayExpenses.fold(0.0, (sum, e) => sum + e.amount);
      
      // Calculate week's spending
      final weekStart = today.subtract(Duration(days: today.weekday - 1));
      final weekExpenses = expenses.where((e) =>
        e.isDebit && e.date.isAfter(weekStart.subtract(const Duration(days: 1)))
      ).toList();
      final weekSpent = weekExpenses.fold(0.0, (sum, e) => sum + e.amount);
      
      // Calculate daily spending for the week (for chart)
      final weekData = <double>[];
      for (int i = 0; i < 7; i++) {
        final day = weekStart.add(Duration(days: i));
        final daySpent = expenses.where((e) =>
          e.isDebit &&
          e.date.year == day.year &&
          e.date.month == day.month &&
          e.date.day == day.day
        ).fold(0.0, (sum, e) => sum + e.amount);
        weekData.add(daySpent);
      }
      
      // Calculate month's spending
      final monthStart = DateTime(now.year, now.month, 1);
      final monthExpenses = expenses.where((e) =>
        e.isDebit && e.date.isAfter(monthStart.subtract(const Duration(days: 1)))
      ).toList();
      final monthSpent = monthExpenses.fold(0.0, (sum, e) => sum + e.amount);
      
      // Get daily limit
      double dailyLimit = 0;
      double progress = 0;
      try {
        final dailyLimitService = DailyLimitService();
        // Note: DailyLimitService needs to be initialized properly
        final limit = dailyLimitService.getDailyLimit();
        if (limit != null && limit.isEnabled) {
          dailyLimit = limit.limit;
          progress = (todaySpent / dailyLimit * 100).clamp(0, 100);
        }
      } catch (e) {
        debugPrint('HomeWidgetService: Error getting daily limit - $e');
      }
      
      // Get streak data
      int currentStreak = 0;
      int longestStreak = 0;
      try {
        final streakService = StreakService();
        // Note: StreakService needs to be initialized properly
        currentStreak = streakService.currentStreak;
        longestStreak = streakService.longestStreak;
      } catch (e) {
        debugPrint('HomeWidgetService: Error getting streak - $e');
      }
      
      // Format currency
      String formatCurrency(double amount) {
        if (amount >= 100000) {
          return '₹${(amount / 100000).toStringAsFixed(1)}L';
        } else if (amount >= 1000) {
          return '₹${(amount / 1000).toStringAsFixed(1)}K';
        }
        return '₹${amount.toStringAsFixed(0)}';
      }
      
      // Save widget data
      await HomeWidget.saveWidgetData<String>(keyTodaySpent, formatCurrency(todaySpent));
      await HomeWidget.saveWidgetData<String>(keyTodayLimit, formatCurrency(dailyLimit));
      await HomeWidget.saveWidgetData<double>(keyTodayProgress, progress);
      await HomeWidget.saveWidgetData<String>(keyWeekSpent, formatCurrency(weekSpent));
      await HomeWidget.saveWidgetData<String>(keyWeekData, jsonEncode(weekData));
      await HomeWidget.saveWidgetData<String>(keyMonthSpent, formatCurrency(monthSpent));
      await HomeWidget.saveWidgetData<int>(keyCurrentStreak, currentStreak);
      await HomeWidget.saveWidgetData<int>(keyLongestStreak, longestStreak);
      await HomeWidget.saveWidgetData<String>(keyLastUpdated, DateFormat('HH:mm').format(now));
      
      // Update widgets
      await HomeWidget.updateWidget(
        name: _androidWidgetName,
        iOSName: _iOSWidgetName,
      );
      
      debugPrint('HomeWidgetService: All widgets updated successfully');
    } catch (e) {
      debugPrint('HomeWidgetService: Error updating widgets - $e');
    }
  }

  /// Update specific widget data after expense change
  static Future<void> onExpenseChanged(List<Expense> expenses) async {
    await updateAllWidgets();
  }

  /// Set theme mode for widgets
  static Future<void> setThemeMode(bool isDark) async {
    await HomeWidget.saveWidgetData<bool>(keyThemeMode, isDark);
    await HomeWidget.updateWidget(
      name: _androidWidgetName,
      iOSName: _iOSWidgetName,
    );
  }

  /// Get widget data for preview/testing
  static Future<Map<String, dynamic>> getWidgetData() async {
    return {
      'todaySpent': await HomeWidget.getWidgetData<String>(keyTodaySpent, defaultValue: '₹0'),
      'todayLimit': await HomeWidget.getWidgetData<String>(keyTodayLimit, defaultValue: '₹0'),
      'todayProgress': await HomeWidget.getWidgetData<double>(keyTodayProgress, defaultValue: 0.0),
      'weekSpent': await HomeWidget.getWidgetData<String>(keyWeekSpent, defaultValue: '₹0'),
      'weekData': await HomeWidget.getWidgetData<String>(keyWeekData, defaultValue: '[0,0,0,0,0,0,0]'),
      'monthSpent': await HomeWidget.getWidgetData<String>(keyMonthSpent, defaultValue: '₹0'),
      'currentStreak': await HomeWidget.getWidgetData<int>(keyCurrentStreak, defaultValue: 0),
      'longestStreak': await HomeWidget.getWidgetData<int>(keyLongestStreak, defaultValue: 0),
      'lastUpdated': await HomeWidget.getWidgetData<String>(keyLastUpdated, defaultValue: '--:--'),
      'isDarkMode': await HomeWidget.getWidgetData<bool>(keyThemeMode, defaultValue: false),
    };
  }
}
