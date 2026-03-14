// Recurring expense model for subscriptions, EMIs, etc.
import 'package:uuid/uuid.dart';

enum RecurrenceFrequency {
  daily,
  weekly,
  biweekly,
  monthly,
  quarterly,
  yearly,
}

extension RecurrenceFrequencyExtension on RecurrenceFrequency {
  String get label {
    switch (this) {
      case RecurrenceFrequency.daily: return 'Daily';
      case RecurrenceFrequency.weekly: return 'Weekly';
      case RecurrenceFrequency.biweekly: return 'Bi-Weekly';
      case RecurrenceFrequency.monthly: return 'Monthly';
      case RecurrenceFrequency.quarterly: return 'Quarterly';
      case RecurrenceFrequency.yearly: return 'Yearly';
    }
  }
  
  int get daysInterval {
    switch (this) {
      case RecurrenceFrequency.daily: return 1;
      case RecurrenceFrequency.weekly: return 7;
      case RecurrenceFrequency.biweekly: return 14;
      case RecurrenceFrequency.monthly: return 30;
      case RecurrenceFrequency.quarterly: return 90;
      case RecurrenceFrequency.yearly: return 365;
    }
  }
}

class RecurringExpense {
  final String id;
  final String name;
  final String description;
  final double amount;
  final String category;
  final RecurrenceFrequency frequency;
  final int dueDay; // Day of month (1-31) for monthly, or day of week (1-7) for weekly
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final List<DateTime> paidDates; // Track which dates have been marked as paid
  final bool autoRecord; // Automatically record expense on due date
  final String? notes;
  final String? paymentMethod;
  
  RecurringExpense({
    String? id,
    required this.name,
    this.description = '',
    required this.amount,
    required this.category,
    this.frequency = RecurrenceFrequency.monthly,
    required this.dueDay,
    DateTime? startDate,
    this.endDate,
    this.isActive = true,
    List<DateTime>? paidDates,
    this.autoRecord = false,
    this.notes,
    this.paymentMethod,
  }) : id = id ?? const Uuid().v4(),
       startDate = startDate ?? DateTime.now(),
       paidDates = paidDates ?? [];
  
  // Get next due date
  DateTime getNextDueDate() {
    final now = DateTime.now();
    DateTime nextDue;
    
    switch (frequency) {
      case RecurrenceFrequency.daily:
        nextDue = DateTime(now.year, now.month, now.day);
        if (nextDue.isBefore(now)) {
          nextDue = nextDue.add(const Duration(days: 1));
        }
        break;
        
      case RecurrenceFrequency.weekly:
        // dueDay is 1-7 (Monday-Sunday)
        final currentWeekday = now.weekday;
        final daysUntilDue = (dueDay - currentWeekday + 7) % 7;
        nextDue = DateTime(now.year, now.month, now.day).add(Duration(days: daysUntilDue == 0 ? 7 : daysUntilDue));
        break;
        
      case RecurrenceFrequency.biweekly:
        final currentWeekday = now.weekday;
        var daysUntilDue = (dueDay - currentWeekday + 7) % 7;
        if (daysUntilDue == 0) daysUntilDue = 14;
        nextDue = DateTime(now.year, now.month, now.day).add(Duration(days: daysUntilDue));
        break;
        
      case RecurrenceFrequency.monthly:
        // dueDay is 1-31
        final effectiveDueDay = _getEffectiveDueDay(now.year, now.month);
        if (now.day <= effectiveDueDay) {
          nextDue = DateTime(now.year, now.month, effectiveDueDay);
        } else {
          final nextMonth = now.month == 12 ? 1 : now.month + 1;
          final nextYear = now.month == 12 ? now.year + 1 : now.year;
          nextDue = DateTime(nextYear, nextMonth, _getEffectiveDueDay(nextYear, nextMonth));
        }
        break;
        
      case RecurrenceFrequency.quarterly:
        final quarterMonth = ((now.month - 1) ~/ 3) * 3 + 1;
        var effectiveDueDay = _getEffectiveDueDay(now.year, quarterMonth);
        nextDue = DateTime(now.year, quarterMonth, effectiveDueDay);
        if (nextDue.isBefore(now)) {
          final nextQuarterMonth = quarterMonth + 3 > 12 ? quarterMonth + 3 - 12 : quarterMonth + 3;
          final nextYear = quarterMonth + 3 > 12 ? now.year + 1 : now.year;
          nextDue = DateTime(nextYear, nextQuarterMonth, _getEffectiveDueDay(nextYear, nextQuarterMonth));
        }
        break;
        
      case RecurrenceFrequency.yearly:
        final effectiveDueDay = _getEffectiveDueDay(now.year, startDate.month);
        nextDue = DateTime(now.year, startDate.month, effectiveDueDay);
        if (nextDue.isBefore(now)) {
          nextDue = DateTime(now.year + 1, startDate.month, _getEffectiveDueDay(now.year + 1, startDate.month));
        }
        break;
    }
    
    return nextDue;
  }
  
  // Get effective due day for a month (handles months with fewer days)
  int _getEffectiveDueDay(int year, int month) {
    final lastDay = DateTime(year, month + 1, 0).day;
    return dueDay > lastDay ? lastDay : dueDay;
  }
  
  // Check if due today
  bool isDueToday() {
    final nextDue = getNextDueDate();
    final now = DateTime.now();
    return nextDue.year == now.year && 
           nextDue.month == now.month && 
           nextDue.day == now.day;
  }
  
  // Check if due within N days
  bool isDueWithinDays(int days) {
    final nextDue = getNextDueDate();
    final now = DateTime.now();
    return nextDue.difference(now).inDays <= days;
  }
  
  // Check if already paid for this cycle
  bool isPaidForCurrentCycle() {
    final nextDue = getNextDueDate();
    return paidDates.any((date) =>
        date.year == nextDue.year &&
        date.month == nextDue.month &&
        date.day == nextDue.day);
  }
  
  // Check if overdue
  bool isOverdue() {
    if (isPaidForCurrentCycle()) return false;
    final nextDue = getNextDueDate();
    final now = DateTime.now();
    return now.isAfter(nextDue);
  }
  
  // Get days until due
  int getDaysUntilDue() {
    final nextDue = getNextDueDate();
    final now = DateTime.now();
    return nextDue.difference(DateTime(now.year, now.month, now.day)).inDays;
  }
  
  // Get status
  RecurringExpenseStatus getStatus() {
    if (!isActive) return RecurringExpenseStatus.inactive;
    if (isPaidForCurrentCycle()) return RecurringExpenseStatus.paid;
    if (isOverdue()) return RecurringExpenseStatus.overdue;
    if (isDueToday()) return RecurringExpenseStatus.dueToday;
    if (isDueWithinDays(3)) return RecurringExpenseStatus.dueSoon;
    return RecurringExpenseStatus.upcoming;
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'amount': amount,
    'category': category,
    'frequency': frequency.name,
    'dueDay': dueDay,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate?.toIso8601String(),
    'isActive': isActive,
    'paidDates': paidDates.map((d) => d.toIso8601String()).toList(),
    'autoRecord': autoRecord,
    'notes': notes,
    'paymentMethod': paymentMethod,
  };
  
  factory RecurringExpense.fromJson(Map<String, dynamic> json) => RecurringExpense(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String? ?? '',
    amount: (json['amount'] as num).toDouble(),
    category: json['category'] as String,
    frequency: RecurrenceFrequency.values.firstWhere(
      (e) => e.name == json['frequency'],
      orElse: () => RecurrenceFrequency.monthly,
    ),
    dueDay: json['dueDay'] as int,
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: json['endDate'] != null ? DateTime.parse(json['endDate'] as String) : null,
    isActive: json['isActive'] as bool? ?? true,
    paidDates: (json['paidDates'] as List<dynamic>?)
        ?.map((e) => DateTime.parse(e as String))
        .toList() ?? [],
    autoRecord: json['autoRecord'] as bool? ?? false,
    notes: json['notes'] as String?,
    paymentMethod: json['paymentMethod'] as String?,
  );
  
  RecurringExpense copyWith({
    String? id,
    String? name,
    String? description,
    double? amount,
    String? category,
    RecurrenceFrequency? frequency,
    int? dueDay,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    List<DateTime>? paidDates,
    bool? autoRecord,
    String? notes,
    String? paymentMethod,
  }) {
    return RecurringExpense(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      dueDay: dueDay ?? this.dueDay,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      paidDates: paidDates ?? this.paidDates,
      autoRecord: autoRecord ?? this.autoRecord,
      notes: notes ?? this.notes,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

enum RecurringExpenseStatus {
  paid,
  dueToday,
  dueSoon, // Due within 3 days
  upcoming,
  overdue,
  inactive,
}

extension RecurringExpenseStatusExtension on RecurringExpenseStatus {
  String get label {
    switch (this) {
      case RecurringExpenseStatus.paid: return 'Paid';
      case RecurringExpenseStatus.dueToday: return 'Due Today';
      case RecurringExpenseStatus.dueSoon: return 'Due Soon';
      case RecurringExpenseStatus.upcoming: return 'Upcoming';
      case RecurringExpenseStatus.overdue: return 'Overdue';
      case RecurringExpenseStatus.inactive: return 'Inactive';
    }
  }
}
