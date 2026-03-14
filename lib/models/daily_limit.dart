/// Daily Spending Limit Model
class DailyLimit {
  final double limit;
  final bool isEnabled;
  final DateTime? lastUpdated;

  DailyLimit({
    required this.limit,
    this.isEnabled = true,
    this.lastUpdated,
  });

  Map<String, dynamic> toJson() => {
    'limit': limit,
    'isEnabled': isEnabled,
    'lastUpdated': lastUpdated?.toIso8601String(),
  };

  factory DailyLimit.fromJson(Map<String, dynamic> json) => DailyLimit(
    limit: (json['limit'] as num?)?.toDouble() ?? 0,
    isEnabled: json['isEnabled'] as bool? ?? true,
    lastUpdated: json['lastUpdated'] != null 
        ? DateTime.parse(json['lastUpdated'] as String)
        : null,
  );

  DailyLimit copyWith({
    double? limit,
    bool? isEnabled,
    DateTime? lastUpdated,
  }) => DailyLimit(
    limit: limit ?? this.limit,
    isEnabled: isEnabled ?? this.isEnabled,
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );
}
