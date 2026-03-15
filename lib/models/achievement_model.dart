import 'package:flutter/material.dart';

/// Achievement types
enum AchievementType {
  streak,
  savings,
  tracking,
  budget,
  milestone,
  special,
}

/// Achievement model
class Achievement {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final AchievementType type;
  final int requiredValue;
  final bool isSecret;
  
  int currentValue;
  bool isUnlocked;
  DateTime? unlockedAt;
  
  Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.type,
    required this.requiredValue,
    this.isSecret = false,
    this.currentValue = 0,
    this.isUnlocked = false,
    this.unlockedAt,
  });
  
  double get progress => (currentValue / requiredValue).clamp(0.0, 1.0);
  
  bool checkUnlock() {
    if (!isUnlocked && currentValue >= requiredValue) {
      isUnlocked = true;
      unlockedAt = DateTime.now();
      return true;
    }
    return false;
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'currentValue': currentValue,
    'isUnlocked': isUnlocked,
    'unlockedAt': unlockedAt?.toIso8601String(),
  };
  
  static Achievement fromSaved(Achievement template, Map<String, dynamic> saved) {
    return Achievement(
      id: template.id,
      name: template.name,
      description: template.description,
      icon: template.icon,
      color: template.color,
      type: template.type,
      requiredValue: template.requiredValue,
      isSecret: template.isSecret,
      currentValue: saved['currentValue'] ?? 0,
      isUnlocked: saved['isUnlocked'] ?? false,
      unlockedAt: saved['unlockedAt'] != null ? DateTime.tryParse(saved['unlockedAt']) : null,
    );
  }
}

/// Predefined achievements
class Achievements {
  // Streak achievements
  static final weekWarrior = Achievement(
    id: 'streak_7',
    name: 'Week Warrior',
    description: 'Maintain a 7-day under-budget streak',
    icon: Icons.local_fire_department,
    color: const Color(0xFFF59E0B),
    type: AchievementType.streak,
    requiredValue: 7,
  );
  
  static final twoWeekChamp = Achievement(
    id: 'streak_14',
    name: 'Two Week Champion',
    description: 'Maintain a 14-day under-budget streak',
    icon: Icons.emoji_events,
    color: const Color(0xFFF97316),
    type: AchievementType.streak,
    requiredValue: 14,
  );
  
  static final monthMaster = Achievement(
    id: 'streak_30',
    name: 'Month Master',
    description: 'Maintain a 30-day under-budget streak',
    icon: Icons.star,
    color: const Color(0xFFEF4444),
    type: AchievementType.streak,
    requiredValue: 30,
  );
  
  static final streakLegend = Achievement(
    id: 'streak_100',
    name: 'Streak Legend',
    description: 'Achieve a 100-day streak!',
    icon: Icons.military_tech,
    color: const Color(0xFFEC4899),
    type: AchievementType.streak,
    requiredValue: 100,
    isSecret: true,
  );
  
  // Tracking achievements
  static final firstExpense = Achievement(
    id: 'first_expense',
    name: 'Getting Started',
    description: 'Add your first expense',
    icon: Icons.play_arrow,
    color: const Color(0xFF10B981),
    type: AchievementType.tracking,
    requiredValue: 1,
  );
  
  static final tracker10 = Achievement(
    id: 'track_10',
    name: 'Consistent Tracker',
    description: 'Track 10 expenses',
    icon: Icons.edit_note,
    color: const Color(0xFF3B82F6),
    type: AchievementType.tracking,
    requiredValue: 10,
  );
  
  static final tracker50 = Achievement(
    id: 'track_50',
    name: 'Expense Expert',
    description: 'Track 50 expenses',
    icon: Icons.auto_awesome,
    color: const Color(0xFF8B5CF6),
    type: AchievementType.tracking,
    requiredValue: 50,
  );
  
  static final tracker100 = Achievement(
    id: 'track_100',
    name: 'Tracking Pro',
    description: 'Track 100 expenses',
    icon: Icons.workspace_premium,
    color: const Color(0xFF6366F1),
    type: AchievementType.tracking,
    requiredValue: 100,
  );
  
  static final tracker500 = Achievement(
    id: 'track_500',
    name: 'Finance Guru',
    description: 'Track 500 expenses',
    icon: Icons.diamond,
    color: const Color(0xFF06B6D4),
    type: AchievementType.tracking,
    requiredValue: 500,
  );
  
  // Budget achievements
  static final budgetCreator = Achievement(
    id: 'budget_first',
    name: 'Budget Planner',
    description: 'Create your first budget',
    icon: Icons.account_balance_wallet,
    color: const Color(0xFF22C55E),
    type: AchievementType.budget,
    requiredValue: 1,
  );
  
  static final budgetMaster = Achievement(
    id: 'budget_5',
    name: 'Budget Master',
    description: 'Create budgets for 5 categories',
    icon: Icons.pie_chart,
    color: const Color(0xFF14B8A6),
    type: AchievementType.budget,
    requiredValue: 5,
  );
  
  static final underBudget = Achievement(
    id: 'under_budget_month',
    name: 'Under Budget',
    description: 'Stay under budget for a full month',
    icon: Icons.savings,
    color: const Color(0xFF059669),
    type: AchievementType.budget,
    requiredValue: 1,
  );
  
  // No-spend achievements
  static final noSpendDay = Achievement(
    id: 'no_spend_1',
    name: 'No Spend Day',
    description: 'Have 1 day with ₹0 spent',
    icon: Icons.money_off,
    color: const Color(0xFF84CC16),
    type: AchievementType.savings,
    requiredValue: 1,
  );
  
  static final noSpendWeek = Achievement(
    id: 'no_spend_7',
    name: 'Frugal Week',
    description: 'Have 7 no-spend days in a month',
    icon: Icons.eco,
    color: const Color(0xFF65A30D),
    type: AchievementType.savings,
    requiredValue: 7,
  );
  
  // Milestone achievements
  static final firstMonth = Achievement(
    id: 'first_month',
    name: 'Monthly Member',
    description: 'Use the app for 1 month',
    icon: Icons.calendar_month,
    color: const Color(0xFFA855F7),
    type: AchievementType.milestone,
    requiredValue: 30,
  );
  
  static final threeMonths = Achievement(
    id: 'three_months',
    name: 'Quarterly Keeper',
    description: 'Use the app for 3 months',
    icon: Icons.view_timeline,
    color: const Color(0xFF7C3AED),
    type: AchievementType.milestone,
    requiredValue: 90,
  );
  
  // Special achievements
  static final nightOwl = Achievement(
    id: 'night_owl',
    name: 'Night Owl',
    description: 'Add an expense after midnight',
    icon: Icons.nightlight_round,
    color: const Color(0xFF4F46E5),
    type: AchievementType.special,
    requiredValue: 1,
    isSecret: true,
  );
  
  static final earlyBird = Achievement(
    id: 'early_bird',
    name: 'Early Bird',
    description: 'Add an expense before 6 AM',
    icon: Icons.wb_twilight,
    color: const Color(0xFFFBBF24),
    type: AchievementType.special,
    requiredValue: 1,
    isSecret: true,
  );
  
  static final bigSpender = Achievement(
    id: 'big_spender',
    name: 'Big Spender',
    description: 'Record a single expense over ₹10,000',
    icon: Icons.attach_money,
    color: const Color(0xFFDC2626),
    type: AchievementType.special,
    requiredValue: 1,
    isSecret: true,
  );
  
  /// Get all achievements
  static List<Achievement> getAll() {
    return [
      // Streak
      weekWarrior,
      twoWeekChamp,
      monthMaster,
      streakLegend,
      // Tracking
      firstExpense,
      tracker10,
      tracker50,
      tracker100,
      tracker500,
      // Budget
      budgetCreator,
      budgetMaster,
      underBudget,
      // Savings
      noSpendDay,
      noSpendWeek,
      // Milestone
      firstMonth,
      threeMonths,
      // Special
      nightOwl,
      earlyBird,
      bigSpender,
    ];
  }
  
  /// Get achievements by type
  static List<Achievement> getByType(AchievementType type) {
    return getAll().where((a) => a.type == type).toList();
  }
}
