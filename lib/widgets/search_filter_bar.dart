import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense_model.dart';

// Filter criteria class
class ExpenseFilterCriteria {
  final String? searchQuery;
  final DateTime? startDate;
  final DateTime? endDate;
  final List<String>? categories;
  final double? minAmount;
  final double? maxAmount;
  final String? paymentMethod;
  final TransactionType? transactionType;
  
  const ExpenseFilterCriteria({
    this.searchQuery,
    this.startDate,
    this.endDate,
    this.categories,
    this.minAmount,
    this.maxAmount,
    this.paymentMethod,
    this.transactionType,
  });
  
  bool get hasFilters => 
      searchQuery != null && searchQuery!.isNotEmpty ||
      startDate != null ||
      endDate != null ||
      categories != null && categories!.isNotEmpty ||
      minAmount != null ||
      maxAmount != null ||
      paymentMethod != null ||
      transactionType != null;
  
  ExpenseFilterCriteria copyWith({
    String? searchQuery,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? categories,
    double? minAmount,
    double? maxAmount,
    String? paymentMethod,
    TransactionType? transactionType,
    bool clearSearchQuery = false,
    bool clearStartDate = false,
    bool clearEndDate = false,
    bool clearCategories = false,
    bool clearMinAmount = false,
    bool clearMaxAmount = false,
    bool clearPaymentMethod = false,
    bool clearTransactionType = false,
  }) {
    return ExpenseFilterCriteria(
      searchQuery: clearSearchQuery ? null : (searchQuery ?? this.searchQuery),
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      categories: clearCategories ? null : (categories ?? this.categories),
      minAmount: clearMinAmount ? null : (minAmount ?? this.minAmount),
      maxAmount: clearMaxAmount ? null : (maxAmount ?? this.maxAmount),
      paymentMethod: clearPaymentMethod ? null : (paymentMethod ?? this.paymentMethod),
      transactionType: clearTransactionType ? null : (transactionType ?? this.transactionType),
    );
  }
}

// Search and Filter Bar Widget
class SearchFilterBar extends StatefulWidget {
  final ExpenseFilterCriteria initialCriteria;
  final Function(ExpenseFilterCriteria) onFilterChanged;
  final VoidCallback? onSearchTap;
  
  const SearchFilterBar({
    Key? key,
    this.initialCriteria = const ExpenseFilterCriteria(),
    required this.onFilterChanged,
    this.onSearchTap,
  }) : super(key: key);

  @override
  State<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends State<SearchFilterBar> {
  late TextEditingController _searchController;
  late ExpenseFilterCriteria _criteria;
  bool _isExpanded = false;
  
  @override
  void initState() {
    super.initState();
    _criteria = widget.initialCriteria;
    _searchController = TextEditingController(text: _criteria.searchQuery);
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  
  void _updateCriteria(ExpenseFilterCriteria newCriteria) {
    setState(() => _criteria = newCriteria);
    widget.onFilterChanged(newCriteria);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Column(
      children: [
        // Search bar
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E30) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _criteria.hasFilters
                  ? const Color(0xFF667EEA)
                  : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
              width: _criteria.hasFilters ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Search icon and input
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search transactions...',
                    hintStyle: TextStyle(
                      color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              _updateCriteria(_criteria.copyWith(clearSearchQuery: true));
                            },
                            child: Icon(
                              Icons.close,
                              color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                              size: 20,
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  onChanged: (value) {
                    _updateCriteria(_criteria.copyWith(searchQuery: value));
                  },
                ),
              ),
              
              // Filter button
              GestureDetector(
                onTap: () => setState(() => _isExpanded = !_isExpanded),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _criteria.hasFilters
                        ? const Color(0xFF667EEA).withOpacity(0.15)
                        : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Stack(
                    children: [
                      Icon(
                        Icons.tune,
                        color: _criteria.hasFilters
                            ? const Color(0xFF667EEA)
                            : (isDark ? Colors.white60 : const Color(0xFF6B7280)),
                        size: 20,
                      ),
                      if (_criteria.hasFilters)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF667EEA),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Expanded filter options
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: _buildFilterOptions(isDark),
          crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
        ),
        
        // Active filter chips
        if (_criteria.hasFilters && !_isExpanded)
          _buildActiveFilterChips(isDark),
      ],
    );
  }
  
  Widget _buildFilterOptions(bool isDark) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date range
          _buildSectionTitle('Date Range', isDark),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildDateButton(
                  'From',
                  _criteria.startDate,
                  isDark,
                  () => _selectDate(isStart: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDateButton(
                  'To',
                  _criteria.endDate,
                  isDark,
                  () => _selectDate(isStart: false),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Categories
          _buildSectionTitle('Categories', isDark),
          const SizedBox(height: 8),
          _buildCategoryChips(isDark),
          
          const SizedBox(height: 16),
          
          // Amount range
          _buildSectionTitle('Amount Range', isDark),
          const SizedBox(height: 8),
          _buildAmountRangeInputs(isDark),
          
          const SizedBox(height: 16),
          
          // Transaction type
          _buildSectionTitle('Transaction Type', isDark),
          const SizedBox(height: 8),
          _buildTransactionTypeChips(isDark),
          
          const SizedBox(height: 16),
          
          // Clear filters button
          GestureDetector(
            onTap: () {
              _searchController.clear();
              _updateCriteria(const ExpenseFilterCriteria());
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFEF4444).withOpacity(0.3),
                ),
              ),
              child: const Text(
                'Clear All Filters',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFEF4444),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        color: isDark ? Colors.white70 : const Color(0xFF374151),
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
  
  Widget _buildDateButton(String label, DateTime? date, bool isDark, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(10),
          border: date != null
              ? Border.all(color: const Color(0xFF667EEA), width: 1.5)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: isDark ? Colors.white60 : const Color(0xFF6B7280),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                date != null 
                    ? DateFormat('MMM d, yyyy').format(date) 
                    : label,
                style: TextStyle(
                  color: date != null
                      ? (isDark ? Colors.white : const Color(0xFF1F2937))
                      : (isDark ? Colors.white38 : const Color(0xFF9CA3AF)),
                  fontSize: 13,
                ),
              ),
            ),
            if (date != null)
              GestureDetector(
                onTap: () {
                  if (label == 'From') {
                    _updateCriteria(_criteria.copyWith(clearStartDate: true));
                  } else {
                    _updateCriteria(_criteria.copyWith(clearEndDate: true));
                  }
                },
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                ),
              ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _selectDate({required bool isStart}) async {
    final now = DateTime.now();
    final initialDate = isStart 
        ? (_criteria.startDate ?? now.subtract(const Duration(days: 30)))
        : (_criteria.endDate ?? now);
    
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    
    if (picked != null) {
      if (isStart) {
        _updateCriteria(_criteria.copyWith(startDate: picked));
      } else {
        _updateCriteria(_criteria.copyWith(endDate: picked));
      }
    }
  }
  
  Widget _buildCategoryChips(bool isDark) {
    final categories = ['Food', 'Shopping', 'Transport', 'Bills', 'Entertainment', 'Health', 'Other'];
    final selectedCategories = _criteria.categories ?? [];
    
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((category) {
        final isSelected = selectedCategories.contains(category);
        return GestureDetector(
          onTap: () {
            final newCategories = List<String>.from(selectedCategories);
            if (isSelected) {
              newCategories.remove(category);
            } else {
              newCategories.add(category);
            }
            _updateCriteria(_criteria.copyWith(
              categories: newCategories.isEmpty ? null : newCategories,
              clearCategories: newCategories.isEmpty,
            ));
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              gradient: isSelected ? const LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ) : null,
              color: isSelected ? null : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              category,
              style: TextStyle(
                color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF6B7280)),
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
  
  Widget _buildAmountRangeInputs(bool isDark) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              keyboardType: TextInputType.number,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Min',
                hintStyle: TextStyle(
                  color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                ),
                prefixText: '₹ ',
                prefixStyle: TextStyle(
                  color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                ),
                border: InputBorder.none,
              ),
              onChanged: (value) {
                final amount = double.tryParse(value);
                _updateCriteria(_criteria.copyWith(
                  minAmount: amount,
                  clearMinAmount: amount == null,
                ));
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'to',
            style: TextStyle(
              color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
            ),
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              keyboardType: TextInputType.number,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Max',
                hintStyle: TextStyle(
                  color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                ),
                prefixText: '₹ ',
                prefixStyle: TextStyle(
                  color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                ),
                border: InputBorder.none,
              ),
              onChanged: (value) {
                final amount = double.tryParse(value);
                _updateCriteria(_criteria.copyWith(
                  maxAmount: amount,
                  clearMaxAmount: amount == null,
                ));
              },
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildTransactionTypeChips(bool isDark) {
    return Row(
      children: [
        _buildTypeChip('All', null, isDark),
        const SizedBox(width: 8),
        _buildTypeChip('Credits', TransactionType.credit, isDark),
        const SizedBox(width: 8),
        _buildTypeChip('Debits', TransactionType.debit, isDark),
      ],
    );
  }
  
  Widget _buildTypeChip(String label, TransactionType? type, bool isDark) {
    final isSelected = _criteria.transactionType == type;
    final Color chipColor;
    if (type == TransactionType.credit) {
      chipColor = const Color(0xFF10B981);
    } else if (type == TransactionType.debit) {
      chipColor = const Color(0xFFEF4444);
    } else {
      chipColor = const Color(0xFF667EEA);
    }
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _updateCriteria(_criteria.copyWith(
            transactionType: type,
            clearTransactionType: type == null,
          ));
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected 
                ? chipColor.withOpacity(0.15) 
                : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6)),
            borderRadius: BorderRadius.circular(10),
            border: isSelected 
                ? Border.all(color: chipColor, width: 1.5) 
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? chipColor : (isDark ? Colors.white60 : const Color(0xFF6B7280)),
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildActiveFilterChips(bool isDark) {
    final chips = <Widget>[];
    
    if (_criteria.startDate != null || _criteria.endDate != null) {
      String dateLabel = '';
      if (_criteria.startDate != null && _criteria.endDate != null) {
        dateLabel = '${DateFormat('MMM d').format(_criteria.startDate!)} - ${DateFormat('MMM d').format(_criteria.endDate!)}';
      } else if (_criteria.startDate != null) {
        dateLabel = 'From ${DateFormat('MMM d').format(_criteria.startDate!)}';
      } else {
        dateLabel = 'Until ${DateFormat('MMM d').format(_criteria.endDate!)}';
      }
      chips.add(_buildFilterChip(dateLabel, isDark, () {
        _updateCriteria(_criteria.copyWith(clearStartDate: true, clearEndDate: true));
      }));
    }
    
    if (_criteria.categories != null && _criteria.categories!.isNotEmpty) {
      chips.add(_buildFilterChip(
        _criteria.categories!.length == 1 
            ? _criteria.categories!.first 
            : '${_criteria.categories!.length} categories',
        isDark,
        () => _updateCriteria(_criteria.copyWith(clearCategories: true)),
      ));
    }
    
    if (_criteria.minAmount != null || _criteria.maxAmount != null) {
      String amountLabel = '';
      if (_criteria.minAmount != null && _criteria.maxAmount != null) {
        amountLabel = '₹${_criteria.minAmount!.toInt()} - ₹${_criteria.maxAmount!.toInt()}';
      } else if (_criteria.minAmount != null) {
        amountLabel = '₹${_criteria.minAmount!.toInt()}+';
      } else {
        amountLabel = 'Up to ₹${_criteria.maxAmount!.toInt()}';
      }
      chips.add(_buildFilterChip(amountLabel, isDark, () {
        _updateCriteria(_criteria.copyWith(clearMinAmount: true, clearMaxAmount: true));
      }));
    }
    
    if (_criteria.transactionType != null) {
      chips.add(_buildFilterChip(
        _criteria.transactionType == TransactionType.credit ? 'Credits' : 'Debits',
        isDark,
        () => _updateCriteria(_criteria.copyWith(clearTransactionType: true)),
      ));
    }
    
    if (chips.isEmpty) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: chips,
      ),
    );
  }
  
  Widget _buildFilterChip(String label, bool isDark, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF667EEA).withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF667EEA).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF667EEA),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close,
              size: 14,
              color: Color(0xFF667EEA),
            ),
          ),
        ],
      ),
    );
  }
}

// Helper function to filter expenses based on criteria
List<Expense> filterExpenses(List<Expense> expenses, ExpenseFilterCriteria criteria) {
  return expenses.where((expense) {
    // Search query
    if (criteria.searchQuery != null && criteria.searchQuery!.isNotEmpty) {
      final query = criteria.searchQuery!.toLowerCase();
      final matchesDescription = expense.description.toLowerCase().contains(query);
      final matchesCategory = expense.category.toLowerCase().contains(query);
      final matchesNotes = expense.rawMessage.toLowerCase().contains(query);
      if (!matchesDescription && !matchesCategory && !matchesNotes) {
        return false;
      }
    }
    
    // Date range
    if (criteria.startDate != null) {
      if (expense.date.isBefore(criteria.startDate!)) {
        return false;
      }
    }
    if (criteria.endDate != null) {
      final endOfDay = DateTime(
        criteria.endDate!.year,
        criteria.endDate!.month,
        criteria.endDate!.day,
        23, 59, 59,
      );
      if (expense.date.isAfter(endOfDay)) {
        return false;
      }
    }
    
    // Categories
    if (criteria.categories != null && criteria.categories!.isNotEmpty) {
      if (!criteria.categories!.contains(expense.category)) {
        return false;
      }
    }
    
    // Amount range
    if (criteria.minAmount != null && expense.amount < criteria.minAmount!) {
      return false;
    }
    if (criteria.maxAmount != null && expense.amount > criteria.maxAmount!) {
      return false;
    }
    
    // Transaction type
    if (criteria.transactionType != null) {
      if (criteria.transactionType == TransactionType.credit && !expense.isCredit) {
        return false;
      }
      if (criteria.transactionType == TransactionType.debit && !expense.isDebit) {
        return false;
      }
    }
    
    return true;
  }).toList();
}
