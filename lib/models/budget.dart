// Budget model for category-based monthly budgets
import 'package:uuid/uuid.dart';

class Budget {
  final String id;
  final String category;
  final double limit;
  final int month; // 1-12
  final int year;
  final DateTime createdAt;
  final bool isActive;
  
  Budget({
    String? id,
    required this.category,
    required this.limit,
    required this.month,
    required this.year,
    DateTime? createdAt,
    this.isActive = true,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();
  
  // Get current progress percentage (0.0 to 1.0+)
  double getProgress(double spent) {
    if (limit <= 0) return 0;
    return spent / limit;
  }
  
  // Get percentage as readable string
  String getProgressPercent(double spent) {
    return '${(getProgress(spent) * 100).toStringAsFixed(1)}%';
  }
  
  // Check if budget is near limit (80%)
  bool isNearLimit(double spent) {
    return getProgress(spent) >= 0.8 && getProgress(spent) < 1.0;
  }
  
  // Check if budget is exceeded
  bool isExceeded(double spent) {
    return getProgress(spent) >= 1.0;
  }
  
  // Get remaining amount
  double getRemaining(double spent) {
    return limit - spent;
  }
  
  // Get alert status
  BudgetAlertStatus getAlertStatus(double spent) {
    final progress = getProgress(spent);
    if (progress >= 1.0) return BudgetAlertStatus.exceeded;
    if (progress >= 0.8) return BudgetAlertStatus.warning;
    if (progress >= 0.5) return BudgetAlertStatus.halfway;
    return BudgetAlertStatus.normal;
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category,
    'limit': limit,
    'month': month,
    'year': year,
    'createdAt': createdAt.toIso8601String(),
    'isActive': isActive,
  };
  
  factory Budget.fromJson(Map<String, dynamic> json) => Budget(
    id: json['id'] as String,
    category: json['category'] as String,
    limit: (json['limit'] as num).toDouble(),
    month: json['month'] as int,
    year: json['year'] as int,
    createdAt: DateTime.parse(json['createdAt'] as String),
    isActive: json['isActive'] as bool? ?? true,
  );
  
  Budget copyWith({
    String? id,
    String? category,
    double? limit,
    int? month,
    int? year,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Budget(
      id: id ?? this.id,
      category: category ?? this.category,
      limit: limit ?? this.limit,
      month: month ?? this.month,
      year: year ?? this.year,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Budget &&
          runtimeType == other.runtimeType &&
          id == other.id;
  
  @override
  int get hashCode => id.hashCode;
}

enum BudgetAlertStatus {
  normal,    // < 50%
  halfway,   // 50-79%
  warning,   // 80-99%
  exceeded,  // >= 100%
}

// Extension for budget alert colors
extension BudgetAlertStatusExtension on BudgetAlertStatus {
  String get label {
    switch (this) {
      case BudgetAlertStatus.normal:
        return 'On Track';
      case BudgetAlertStatus.halfway:
        return 'Halfway';
      case BudgetAlertStatus.warning:
        return 'Near Limit';
      case BudgetAlertStatus.exceeded:
        return 'Over Budget';
    }
  }
}
