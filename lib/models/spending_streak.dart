/// Spending Streak Model for gamification
class SpendingStreak {
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastUnderBudgetDate;
  final List<DateTime> streakDates;

  SpendingStreak({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastUnderBudgetDate,
    this.streakDates = const [],
  });

  Map<String, dynamic> toJson() => {
    'currentStreak': currentStreak,
    'longestStreak': longestStreak,
    'lastUnderBudgetDate': lastUnderBudgetDate?.toIso8601String(),
    'streakDates': streakDates.map((d) => d.toIso8601String()).toList(),
  };

  factory SpendingStreak.fromJson(Map<String, dynamic> json) => SpendingStreak(
    currentStreak: json['currentStreak'] as int? ?? 0,
    longestStreak: json['longestStreak'] as int? ?? 0,
    lastUnderBudgetDate: json['lastUnderBudgetDate'] != null 
        ? DateTime.parse(json['lastUnderBudgetDate'] as String)
        : null,
    streakDates: (json['streakDates'] as List<dynamic>?)
        ?.map((d) => DateTime.parse(d as String))
        .toList() ?? [],
  );

  SpendingStreak copyWith({
    int? currentStreak,
    int? longestStreak,
    DateTime? lastUnderBudgetDate,
    List<DateTime>? streakDates,
  }) => SpendingStreak(
    currentStreak: currentStreak ?? this.currentStreak,
    longestStreak: longestStreak ?? this.longestStreak,
    lastUnderBudgetDate: lastUnderBudgetDate ?? this.lastUnderBudgetDate,
    streakDates: streakDates ?? this.streakDates,
  );

  /// Check if streak is active (was under budget yesterday or today)
  bool get isActive {
    if (lastUnderBudgetDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final lastDate = DateTime(
      lastUnderBudgetDate!.year,
      lastUnderBudgetDate!.month,
      lastUnderBudgetDate!.day,
    );
    return lastDate == today || lastDate == yesterday;
  }

  /// Get streak emoji based on length
  String get streakEmoji {
    if (currentStreak >= 30) return '🔥🏆';
    if (currentStreak >= 14) return '🔥🌟';
    if (currentStreak >= 7) return '🔥';
    if (currentStreak >= 3) return '✨';
    return '💪';
  }

  /// Get streak message
  String get streakMessage {
    if (currentStreak == 0) return 'Start your streak today!';
    if (currentStreak == 1) return 'Great start! Keep it going!';
    if (currentStreak < 7) return '$currentStreak days under budget!';
    if (currentStreak < 14) return 'Amazing week! $currentStreak day streak!';
    if (currentStreak < 30) return 'Incredible! $currentStreak days strong!';
    return 'Legendary! $currentStreak day streak! 🏆';
  }
}

/// Recently deleted expense for undo functionality
class DeletedExpense {
  final Map<String, dynamic> expenseJson;
  final DateTime deletedAt;
  final Duration undoDuration;

  DeletedExpense({
    required this.expenseJson,
    required this.deletedAt,
    this.undoDuration = const Duration(seconds: 30),
  });

  bool get canUndo {
    return DateTime.now().difference(deletedAt) < undoDuration;
  }

  int get secondsRemaining {
    final elapsed = DateTime.now().difference(deletedAt);
    final remaining = undoDuration - elapsed;
    return remaining.inSeconds > 0 ? remaining.inSeconds : 0;
  }
}
