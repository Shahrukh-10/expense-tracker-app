import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/achievement_model.dart';
import '../models/expense_model.dart';

/// Service to manage achievements and badges
class AchievementService extends ChangeNotifier {
  static const String _keyAchievements = 'achievements_data';
  static const String _keyFirstUseDate = 'first_use_date';
  
  List<Achievement> _achievements = [];
  List<Achievement> _newlyUnlocked = [];
  DateTime? _firstUseDate;
  
  List<Achievement> get achievements => _achievements;
  List<Achievement> get unlockedAchievements => _achievements.where((a) => a.isUnlocked).toList();
  List<Achievement> get lockedAchievements => _achievements.where((a) => !a.isUnlocked && !a.isSecret).toList();
  List<Achievement> get newlyUnlocked => _newlyUnlocked;
  int get totalUnlocked => unlockedAchievements.length;
  int get totalAchievements => _achievements.where((a) => !a.isSecret || a.isUnlocked).length;
  
  /// Initialize achievements
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load first use date
    final firstUseDateStr = prefs.getString(_keyFirstUseDate);
    if (firstUseDateStr != null) {
      _firstUseDate = DateTime.tryParse(firstUseDateStr);
    } else {
      _firstUseDate = DateTime.now();
      await prefs.setString(_keyFirstUseDate, _firstUseDate!.toIso8601String());
    }
    
    // Load saved achievement data
    final savedData = prefs.getString(_keyAchievements);
    Map<String, dynamic> savedMap = {};
    if (savedData != null) {
      try {
        savedMap = jsonDecode(savedData);
      } catch (e) {
        debugPrint('Error parsing achievements: $e');
      }
    }
    
    // Initialize achievements with saved data
    _achievements = Achievements.getAll().map((template) {
      final saved = savedMap[template.id] as Map<String, dynamic>?;
      if (saved != null) {
        return Achievement.fromSaved(template, saved);
      }
      return template;
    }).toList();
    
    notifyListeners();
  }
  
  /// Save achievements to storage
  Future<void> _saveAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, dynamic>{};
    for (final achievement in _achievements) {
      data[achievement.id] = achievement.toJson();
    }
    await prefs.setString(_keyAchievements, jsonEncode(data));
  }
  
  /// Update achievements based on current app state
  Future<List<Achievement>> updateProgress({
    required int totalExpenses,
    required int currentStreak,
    required int budgetCount,
    required int noSpendDays,
    required bool wasUnderBudgetThisMonth,
  }) async {
    _newlyUnlocked = [];
    
    // Update tracking achievements
    _updateAchievement('first_expense', totalExpenses);
    _updateAchievement('track_10', totalExpenses);
    _updateAchievement('track_50', totalExpenses);
    _updateAchievement('track_100', totalExpenses);
    _updateAchievement('track_500', totalExpenses);
    
    // Update streak achievements
    _updateAchievement('streak_7', currentStreak);
    _updateAchievement('streak_14', currentStreak);
    _updateAchievement('streak_30', currentStreak);
    _updateAchievement('streak_100', currentStreak);
    
    // Update budget achievements
    _updateAchievement('budget_first', budgetCount);
    _updateAchievement('budget_5', budgetCount);
    if (wasUnderBudgetThisMonth) {
      _updateAchievement('under_budget_month', 1);
    }
    
    // Update no-spend achievements
    _updateAchievement('no_spend_1', noSpendDays);
    _updateAchievement('no_spend_7', noSpendDays);
    
    // Update milestone achievements (days using app)
    if (_firstUseDate != null) {
      final daysUsing = DateTime.now().difference(_firstUseDate!).inDays;
      _updateAchievement('first_month', daysUsing);
      _updateAchievement('three_months', daysUsing);
    }
    
    if (_newlyUnlocked.isNotEmpty) {
      await _saveAchievements();
      notifyListeners();
    }
    
    return _newlyUnlocked;
  }
  
  /// Check and update a specific achievement
  void _updateAchievement(String id, int value) {
    final achievement = _achievements.firstWhere(
      (a) => a.id == id,
      orElse: () => throw Exception('Achievement not found: $id'),
    );
    
    if (!achievement.isUnlocked) {
      achievement.currentValue = value;
      if (achievement.checkUnlock()) {
        _newlyUnlocked.add(achievement);
      }
    }
  }
  
  /// Check expense-based special achievements
  Future<List<Achievement>> checkExpenseAchievements(Expense expense) async {
    _newlyUnlocked = [];
    
    // Check night owl (after midnight, before 6 AM)
    if (expense.date.hour >= 0 && expense.date.hour < 6) {
      if (expense.date.hour >= 0 && expense.date.hour < 2) {
        _checkSpecialAchievement('night_owl');
      } else {
        _checkSpecialAchievement('early_bird');
      }
    }
    
    // Check big spender
    if (expense.amount >= 10000) {
      _checkSpecialAchievement('big_spender');
    }
    
    if (_newlyUnlocked.isNotEmpty) {
      await _saveAchievements();
      notifyListeners();
    }
    
    return _newlyUnlocked;
  }
  
  /// Check and unlock a special achievement
  void _checkSpecialAchievement(String id) {
    final achievement = _achievements.firstWhere(
      (a) => a.id == id,
      orElse: () => throw Exception('Achievement not found: $id'),
    );
    
    if (!achievement.isUnlocked) {
      achievement.currentValue = 1;
      if (achievement.checkUnlock()) {
        _newlyUnlocked.add(achievement);
      }
    }
  }
  
  /// Clear newly unlocked achievements (after showing notification)
  void clearNewlyUnlocked() {
    _newlyUnlocked = [];
  }
  
  /// Get achievement by ID
  Achievement? getAchievement(String id) {
    try {
      return _achievements.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }
  
  /// Calculate monthly score (0-100)
  int calculateMonthlyScore({
    required int daysUnderBudget,
    required int totalDays,
    required double budgetUtilization,
    required int streakDays,
  }) {
    if (totalDays == 0) return 0;
    
    // Score components:
    // - Under budget days: 40%
    // - Budget utilization (lower is better): 30%
    // - Streak: 30%
    
    final underBudgetScore = (daysUnderBudget / totalDays * 40).round();
    final utilizationScore = ((1 - budgetUtilization.clamp(0, 1)) * 30).round();
    final streakScore = (streakDays.clamp(0, 30) / 30 * 30).round();
    
    return (underBudgetScore + utilizationScore + streakScore).clamp(0, 100);
  }
  
  /// Get achievement badge color based on type
  Color getTypeBadgeColor(AchievementType type) {
    switch (type) {
      case AchievementType.streak:
        return const Color(0xFFF59E0B);
      case AchievementType.savings:
        return const Color(0xFF10B981);
      case AchievementType.tracking:
        return const Color(0xFF3B82F6);
      case AchievementType.budget:
        return const Color(0xFF22C55E);
      case AchievementType.milestone:
        return const Color(0xFF8B5CF6);
      case AchievementType.special:
        return const Color(0xFFEC4899);
    }
  }
  
  /// Get achievement type display name
  String getTypeDisplayName(AchievementType type) {
    switch (type) {
      case AchievementType.streak:
        return 'Streak';
      case AchievementType.savings:
        return 'Savings';
      case AchievementType.tracking:
        return 'Tracking';
      case AchievementType.budget:
        return 'Budget';
      case AchievementType.milestone:
        return 'Milestone';
      case AchievementType.special:
        return 'Special';
    }
  }
}
