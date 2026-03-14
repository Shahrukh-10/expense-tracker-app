import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Reusable horizontal date range selector with quick filter chips
/// Used on home screen and SMS import screen
class DateRangeSelector extends StatelessWidget {
  final String selectedFilter;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isDark;
  final Function(String) onQuickFilterTap;
  final VoidCallback onCustomDateTap;
  final VoidCallback? onClearFilter;

  const DateRangeSelector({
    Key? key,
    required this.selectedFilter,
    this.startDate,
    this.endDate,
    required this.isDark,
    required this.onQuickFilterTap,
    required this.onCustomDateTap,
    this.onClearFilter,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasFilter = startDate != null && endDate != null;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Quick filter chips
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E30) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Row(
                  children: ['Week', 'Month', 'Year', 'All'].map((period) {
                    final isSelected = selectedFilter == period;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => onQuickFilterTap(period),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            gradient: isSelected ? const LinearGradient(
                              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                            ) : null,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            period,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isSelected 
                                  ? Colors.white 
                                  : (isDark ? Colors.white60 : const Color(0xFF6B7280)),
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Custom date picker button
            GestureDetector(
              onTap: onCustomDateTap,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: hasFilter && selectedFilter == 'Custom'
                      ? const Color(0xFF667EEA).withOpacity(0.15)
                      : (isDark ? const Color(0xFF1E1E30) : Colors.white),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                  ),
                ),
                child: const Icon(
                  Icons.date_range,
                  color: Color(0xFF667EEA),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        
        // Date range display (if custom)
        if (hasFilter) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF667EEA).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${DateFormat('MMM d').format(startDate!)} - ${DateFormat('MMM d, yyyy').format(endDate!)}',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : const Color(0xFF667EEA),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (onClearFilter != null) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onClearFilter,
                    child: const Icon(
                      Icons.close,
                      color: Color(0xFF667EEA),
                      size: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Helper class to manage date range state
class DateRangeHelper {
  /// Get date range for a quick filter
  static Map<String, DateTime?> getDateRangeForFilter(String filter) {
    final now = DateTime.now();
    
    switch (filter) {
      case 'Week':
        return {
          'start': now.subtract(const Duration(days: 7)),
          'end': now,
        };
      case 'Month':
        return {
          'start': DateTime(now.year, now.month, 1),
          'end': now,
        };
      case 'Year':
        return {
          'start': DateTime(now.year, 1, 1),
          'end': now,
        };
      case 'All':
      default:
        return {'start': null, 'end': null};
    }
  }
}
