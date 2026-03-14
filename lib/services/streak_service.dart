import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/spending_streak.dart';
import '../models/expense_model.dart';
import '../models/daily_limit.dart';

/// Service to manage spending streaks
class StreakService {
  static const String _streakKey = 'spending_streak';
  static const String _dailyLimitKey = 'daily_limit';
  late SharedPreferences _prefs;

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Get current streak
  SpendingStreak getStreak() {
    final data = _prefs.getString(_streakKey);
    if (data == null) return SpendingStreak();
    return SpendingStreak.fromJson(jsonDecode(data));
  }

  /// Save streak
  Future<void> _saveStreak(SpendingStreak streak) async {
    await _prefs.setString(_streakKey, jsonEncode(streak.toJson()));
  }

  /// Get daily limit
  DailyLimit? getDailyLimit() {
    final data = _prefs.getString(_dailyLimitKey);
    if (data == null) return null;
    return DailyLimit.fromJson(jsonDecode(data));
  }

  /// Update streak based on today's spending
  Future<SpendingStreak> updateStreak(List<Expense> expenses) async {
    final limit = getDailyLimit();
    if (limit == null || !limit.isEnabled) {
      return getStreak();
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Calculate today's spending
    final todaySpending = expenses
        .where((e) => 
            e.isDebit && 
            !e.isInactive &&
            e.date.year == today.year &&
            e.date.month == today.month &&
            e.date.day == today.day)
        .fold(0.0, (sum, e) => sum + e.amount);

    final currentStreak = getStreak();
    final isUnderBudget = todaySpending <= limit.limit;

    if (isUnderBudget) {
      return await _incrementStreak(currentStreak, today);
    } else {
      // Check if we need to reset streak
      final lastDate = currentStreak.lastUnderBudgetDate;
      if (lastDate != null) {
        final lastDateNorm = DateTime(lastDate.year, lastDate.month, lastDate.day);
        if (lastDateNorm != today) {
          // Different day and over budget - streak continues from last under budget day
          // Don't break streak yet, user might reduce spending later today
        }
      }
      return currentStreak;
    }
  }

  Future<SpendingStreak> _incrementStreak(SpendingStreak current, DateTime today) async {
    final lastDate = current.lastUnderBudgetDate;
    int newStreak = current.currentStreak;
    List<DateTime> newDates = List.from(current.streakDates);

    if (lastDate == null) {
      // First day of streak
      newStreak = 1;
      newDates = [today];
    } else {
      final lastDateNorm = DateTime(lastDate.year, lastDate.month, lastDate.day);
      final yesterday = today.subtract(const Duration(days: 1));

      if (lastDateNorm == today) {
        // Already counted today
        return current;
      } else if (lastDateNorm == yesterday) {
        // Consecutive day - increment streak
        newStreak = current.currentStreak + 1;
        newDates.add(today);
        // Keep only last 90 days
        if (newDates.length > 90) {
          newDates = newDates.sublist(newDates.length - 90);
        }
      } else {
        // Streak broken - start new one
        newStreak = 1;
        newDates = [today];
      }
    }

    final newLongest = newStreak > current.longestStreak 
        ? newStreak 
        : current.longestStreak;

    final newStreakData = SpendingStreak(
      currentStreak: newStreak,
      longestStreak: newLongest,
      lastUnderBudgetDate: today,
      streakDates: newDates,
    );

    await _saveStreak(newStreakData);
    return newStreakData;
  }

  /// Reset streak (when going over budget)
  Future<SpendingStreak> breakStreak() async {
    final current = getStreak();
    final newStreakData = SpendingStreak(
      currentStreak: 0,
      longestStreak: current.longestStreak,
      lastUnderBudgetDate: null,
      streakDates: [],
    );
    await _saveStreak(newStreakData);
    return newStreakData;
  }

  /// Get streak statistics
  StreakStats getStats(List<Expense> expenses) {
    final streak = getStreak();
    final limit = getDailyLimit();
    
    // Calculate days under budget in last 30 days
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    
    int daysUnderBudget = 0;
    int daysOverBudget = 0;
    double totalSaved = 0;
    
    if (limit != null && limit.isEnabled) {
      for (int i = 0; i < 30; i++) {
        final day = now.subtract(Duration(days: i));
        final dayStart = DateTime(day.year, day.month, day.day);
        
        final daySpending = expenses
            .where((e) => 
                e.isDebit && 
                !e.isInactive &&
                e.date.year == dayStart.year &&
                e.date.month == dayStart.month &&
                e.date.day == dayStart.day)
            .fold(0.0, (sum, e) => sum + e.amount);
        
        if (daySpending <= limit.limit) {
          daysUnderBudget++;
          totalSaved += (limit.limit - daySpending);
        } else {
          daysOverBudget++;
        }
      }
    }

    return StreakStats(
      currentStreak: streak.currentStreak,
      longestStreak: streak.longestStreak,
      daysUnderBudgetLast30: daysUnderBudget,
      daysOverBudgetLast30: daysOverBudget,
      totalSavedLast30: totalSaved,
      isActive: streak.isActive,
      emoji: streak.streakEmoji,
      message: streak.streakMessage,
    );
  }
}

/// Streak statistics for display
class StreakStats {
  final int currentStreak;
  final int longestStreak;
  final int daysUnderBudgetLast30;
  final int daysOverBudgetLast30;
  final double totalSavedLast30;
  final bool isActive;
  final String emoji;
  final String message;

  StreakStats({
    required this.currentStreak,
    required this.longestStreak,
    required this.daysUnderBudgetLast30,
    required this.daysOverBudgetLast30,
    required this.totalSavedLast30,
    required this.isActive,
    required this.emoji,
    required this.message,
  });

  double get successRate => daysUnderBudgetLast30 + daysOverBudgetLast30 > 0
      ? daysUnderBudgetLast30 / (daysUnderBudgetLast30 + daysOverBudgetLast30) * 100
      : 0;
}
