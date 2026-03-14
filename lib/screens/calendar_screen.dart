import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../providers/expense_provider.dart';
import '../models/expense_model.dart';
import '../widgets/glass/glass_card.dart';
import '../widgets/glass/glass_app_bar.dart';
import '../widgets/glass/glass_bottom_sheet.dart';
import '../widgets/premium/premium_transaction_tile.dart';
import '../widgets/states/empty_state.dart';

/// Premium calendar screen with heatmap and glass UI
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  
  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: GlassAppBar(
        title: 'Calendar',
        actions: [
          GlassAppBarAction(
            icon: Icons.today_rounded,
            tooltip: 'Today',
            onPressed: () {
              setState(() {
                _focusedDay = DateTime.now();
                _selectedDay = DateTime.now();
              });
              HapticFeedback.selectionClick();
            },
          ),
        ],
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, provider, _) {
          final expenses = provider.allExpenses;
          final dayExpenses = _getExpensesForDay(expenses, _selectedDay ?? _focusedDay);
          final dailyTotals = _calculateDailyTotals(expenses);
          
          return Column(
            children: [
              // Calendar
              GlassCard(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                child: TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  calendarFormat: _calendarFormat,
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                    HapticFeedback.selectionClick();
                    _showDayDetail(context, selectedDay, dailyTotals[_dayKey(selectedDay)]);
                  },
                  onFormatChanged: (format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  },
                  onPageChanged: (focusedDay) {
                    setState(() {
                      _focusedDay = focusedDay;
                    });
                  },
                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (context, day, focusedDay) {
                      return _buildDayCell(day, dailyTotals, isDark, false, false);
                    },
                    selectedBuilder: (context, day, focusedDay) {
                      return _buildDayCell(day, dailyTotals, isDark, true, false);
                    },
                    todayBuilder: (context, day, focusedDay) {
                      return _buildDayCell(day, dailyTotals, isDark, false, true);
                    },
                    outsideBuilder: (context, day, focusedDay) {
                      return _buildOutsideDayCell(day, isDark);
                    },
                  ),
                  headerStyle: HeaderStyle(
                    formatButtonVisible: true,
                    titleCentered: true,
                    formatButtonDecoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    formatButtonTextStyle: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    titleTextStyle: TextStyle(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                    leftChevronIcon: Icon(
                      Icons.chevron_left_rounded,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                    rightChevronIcon: Icon(
                      Icons.chevron_right_rounded,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  daysOfWeekStyle: DaysOfWeekStyle(
                    weekdayStyle: TextStyle(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.lightTextTertiary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    weekendStyle: TextStyle(
                      color: isDark
                          ? AppColors.darkTextTertiary.withOpacity(0.7)
                          : AppColors.lightTextTertiary.withOpacity(0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.05),
              
              // Legend
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildLegend(isDark),
              ),
              
              const SizedBox(height: 16),
              
              // Selected day info
              Expanded(
                child: _buildSelectedDayInfo(dayExpenses, isDark),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDayCell(
    DateTime day,
    Map<String, double> dailyTotals,
    bool isDark,
    bool isSelected,
    bool isToday,
  ) {
    final key = _dayKey(day);
    final total = dailyTotals[key] ?? 0;
    final intensity = _getIntensity(total);
    final color = _getHeatmapColor(intensity);
    
    return Container(
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primary
            : (total > 0 ? color.withOpacity(intensity * 0.3 + 0.1) : null),
        borderRadius: BorderRadius.circular(10),
        border: isToday && !isSelected
            ? Border.all(color: AppColors.primary, width: 2)
            : null,
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.4),
                  blurRadius: 8,
                  spreadRadius: -2,
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Center(
            child: Text(
              '${day.day}',
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : (isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary),
                fontSize: 14,
                fontWeight: isToday || isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
          // Indicator dot for days with expenses
          if (total > 0 && !isSelected)
            Positioned(
              bottom: 4,
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOutsideDayCell(DateTime day, bool isDark) {
    return Container(
      margin: const EdgeInsets.all(3),
      child: Center(
        child: Text(
          '${day.day}',
          style: TextStyle(
            color: isDark
                ? Colors.white.withOpacity(0.2)
                : Colors.grey.shade400,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Less',
          style: TextStyle(
            color: isDark
                ? AppColors.darkTextTertiary
                : AppColors.lightTextTertiary,
            fontSize: 11,
          ),
        ),
        const SizedBox(width: 8),
        ...[0.1, 0.3, 0.5, 0.7, 1.0].map((intensity) {
          final color = _getHeatmapColor(intensity);
          return Container(
            width: 16,
            height: 16,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(intensity * 0.4 + 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }),
        const SizedBox(width: 8),
        Text(
          'More',
          style: TextStyle(
            color: isDark
                ? AppColors.darkTextTertiary
                : AppColors.lightTextTertiary,
            fontSize: 11,
          ),
        ),
      ],
    ).animate().fadeIn(delay: 200.ms, duration: 300.ms);
  }

  Widget _buildSelectedDayInfo(List<Expense> expenses, bool isDark) {
    final selectedDay = _selectedDay ?? _focusedDay;
    final total = expenses.fold(0.0, (sum, e) => sum + e.amount);
    
    return GlassCard(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withOpacity(0.03)
                  : Colors.grey.withOpacity(0.05),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('EEEE').format(selectedDay),
                      style: TextStyle(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      DateFormat('MMMM d, y').format(selectedDay),
                      style: TextStyle(
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.lightTextTertiary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                if (expenses.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '₹${_formatAmount(total)}',
                      style: TextStyle(
                        color: AppColors.danger,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          // Expenses list
          Expanded(
            child: expenses.isEmpty
                ? Center(
                    child: CalendarDayEmptyState(
                      date: DateFormat('MMM d').format(selectedDay),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: expenses.length,
                    itemBuilder: (context, index) {
                      final expense = expenses[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: PremiumTransactionTile(
                          title: expense.description,
                          amount: expense.amount,
                          isExpense: expense.isDebit,
                          category: expense.category,
                          dateTime: expense.date,
                          animationIndex: index,
                          showSwipeActions: false,
                          categoryColor: AppColors.getCategoryColor(expense.category),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.05);
  }

  void _showDayDetail(BuildContext context, DateTime day, double? total) {
    // Optional: Show a detailed bottom sheet for the selected day
    if (total != null && total > 0) {
      HapticFeedback.mediumImpact();
    }
  }

  List<Expense> _getExpensesForDay(List<Expense> expenses, DateTime day) {
    return expenses.where((expense) {
      return expense.date.year == day.year &&
          expense.date.month == day.month &&
          expense.date.day == day.day &&
          expense.isDebit &&
          !expense.isInactive;
    }).toList();
  }

  Map<String, double> _calculateDailyTotals(List<Expense> expenses) {
    final totals = <String, double>{};
    
    for (var expense in expenses) {
      if (expense.isDebit && !expense.isInactive) {
        final key = _dayKey(expense.date);
        totals[key] = (totals[key] ?? 0) + expense.amount;
      }
    }
    
    return totals;
  }

  String _dayKey(DateTime day) {
    return '${day.year}-${day.month}-${day.day}';
  }

  double _getIntensity(double amount) {
    // Define thresholds for heatmap intensity
    if (amount == 0) return 0;
    if (amount < 500) return 0.2;
    if (amount < 1000) return 0.4;
    if (amount < 2000) return 0.6;
    if (amount < 5000) return 0.8;
    return 1.0;
  }

  Color _getHeatmapColor(double intensity) {
    // Green to red gradient based on spending
    if (intensity <= 0.3) return AppColors.success;
    if (intensity <= 0.5) return AppColors.warning;
    if (intensity <= 0.7) return const Color(0xFFFF8C00); // Orange
    return AppColors.danger;
  }

  String _formatAmount(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }
}
