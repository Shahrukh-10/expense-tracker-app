import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recurring_expense.dart';
import '../services/recurring_expense_service.dart';

class RecurringScreen extends StatefulWidget {
  const RecurringScreen({Key? key}) : super(key: key);

  @override
  State<RecurringScreen> createState() => _RecurringScreenState();
}

class _RecurringScreenState extends State<RecurringScreen> {
  late RecurringExpenseService _service;
  List<RecurringExpense> _expenses = [];
  bool _isInitialized = false;
  bool _showInactive = false;
  
  final List<String> _categories = [
    'Subscriptions',
    'Bills',
    'EMI',
    'Insurance',
    'Rent',
    'Utilities',
    'Other',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _initService();
      _isInitialized = true;
    }
  }

  Future<void> _initService() async {
    _service = RecurringExpenseService();
    final prefs = await SharedPreferences.getInstance();
    await _service.initialize(prefs);
    if (!mounted) return;
    _loadExpenses();
  }

  void _loadExpenses() {
    setState(() {
      _expenses = _showInactive 
          ? _service.getAllRecurringExpenses()
          : _service.getActiveRecurringExpenses();
      // Sort by due date
      _expenses.sort((a, b) => a.getNextDueDate().compareTo(b.getNextDueDate()));
    });
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: amount % 1 == 0 ? 0 : 2,
    );
    return formatter.format(amount);
  }

  Color _getStatusColor(RecurringExpenseStatus status) {
    switch (status) {
      case RecurringExpenseStatus.paid:
        return const Color(0xFF10B981);
      case RecurringExpenseStatus.dueToday:
        return const Color(0xFFEF4444);
      case RecurringExpenseStatus.dueSoon:
        return const Color(0xFFF59E0B);
      case RecurringExpenseStatus.upcoming:
        return const Color(0xFF3B82F6);
      case RecurringExpenseStatus.overdue:
        return const Color(0xFFDC2626);
      case RecurringExpenseStatus.inactive:
        return const Color(0xFF6B7280);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'subscriptions': return Icons.subscriptions_rounded;
      case 'bills': return Icons.receipt_long_rounded;
      case 'emi': return Icons.account_balance_rounded;
      case 'insurance': return Icons.shield_rounded;
      case 'rent': return Icons.home_rounded;
      case 'utilities': return Icons.bolt_rounded;
      default: return Icons.repeat_rounded;
    }
  }

  void _showAddEditSheet({RecurringExpense? expense}) {
    final isEdit = expense != null;
    final nameController = TextEditingController(text: expense?.name ?? '');
    final amountController = TextEditingController(
      text: expense != null ? expense.amount.toString() : '',
    );
    final notesController = TextEditingController(text: expense?.notes ?? '');
    String? selectedCategory = expense?.category ?? _categories[0];
    RecurrenceFrequency selectedFrequency = expense?.frequency ?? RecurrenceFrequency.monthly;
    int selectedDueDay = expense?.dueDay ?? DateTime.now().day;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E30) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handle bar
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white24 : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // Title
                      Text(
                        isEdit ? 'Edit Recurring Expense' : 'Add Recurring Expense',
                        style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF1F2937),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Name input
                      _buildInputField(
                        'Name',
                        nameController,
                        'e.g., Netflix, Rent, EMI',
                        isDark,
                      ),
                      const SizedBox(height: 16),
                      
                      // Amount input
                      _buildInputField(
                        'Amount',
                        amountController,
                        '0',
                        isDark,
                        isAmount: true,
                      ),
                      const SizedBox(height: 16),
                      
                      // Category selector
                      Text(
                        'Category',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : const Color(0xFF374151),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _categories.map((cat) {
                          final isSelected = selectedCategory == cat;
                          return GestureDetector(
                            onTap: () => setSheetState(() => selectedCategory = cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: isSelected ? const LinearGradient(
                                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                                ) : null,
                                color: isSelected ? null : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6)),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _getCategoryIcon(cat),
                                    size: 16,
                                    color: isSelected ? Colors.white : (isDark ? Colors.white60 : const Color(0xFF6B7280)),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    cat,
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF374151)),
                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      
                      // Frequency selector
                      Text(
                        'Frequency',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : const Color(0xFF374151),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButton<RecurrenceFrequency>(
                          value: selectedFrequency,
                          isExpanded: true,
                          underline: const SizedBox(),
                          dropdownColor: isDark ? const Color(0xFF2D2D44) : Colors.white,
                          style: TextStyle(
                            color: isDark ? Colors.white : const Color(0xFF1F2937),
                            fontSize: 16,
                          ),
                          items: RecurrenceFrequency.values.map((freq) {
                            return DropdownMenuItem(
                              value: freq,
                              child: Text(freq.label),
                            );
                          }).toList(),
                          onChanged: (value) => setSheetState(() => selectedFrequency = value!),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Due day selector
                      Text(
                        selectedFrequency == RecurrenceFrequency.weekly || 
                        selectedFrequency == RecurrenceFrequency.biweekly
                            ? 'Due Day of Week'
                            : 'Due Day of Month',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : const Color(0xFF374151),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButton<int>(
                          value: selectedDueDay.clamp(1, 
                            selectedFrequency == RecurrenceFrequency.weekly || 
                            selectedFrequency == RecurrenceFrequency.biweekly ? 7 : 31),
                          isExpanded: true,
                          underline: const SizedBox(),
                          dropdownColor: isDark ? const Color(0xFF2D2D44) : Colors.white,
                          style: TextStyle(
                            color: isDark ? Colors.white : const Color(0xFF1F2937),
                            fontSize: 16,
                          ),
                          items: List.generate(
                            selectedFrequency == RecurrenceFrequency.weekly || 
                            selectedFrequency == RecurrenceFrequency.biweekly ? 7 : 31,
                            (i) => i + 1,
                          ).map((day) {
                            String label;
                            if (selectedFrequency == RecurrenceFrequency.weekly || 
                                selectedFrequency == RecurrenceFrequency.biweekly) {
                              const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
                              label = days[day - 1];
                            } else {
                              label = day.toString();
                            }
                            return DropdownMenuItem(
                              value: day,
                              child: Text(label),
                            );
                          }).toList(),
                          onChanged: (value) => setSheetState(() => selectedDueDay = value!),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Notes input
                      _buildInputField(
                        'Notes (Optional)',
                        notesController,
                        'Additional notes...',
                        isDark,
                        maxLines: 2,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Save button
                      GestureDetector(
                        onTap: () async {
                          if (nameController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please enter a name')),
                            );
                            return;
                          }
                          
                          final amount = double.tryParse(amountController.text);
                          if (amount == null || amount <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please enter a valid amount')),
                            );
                            return;
                          }
                          
                          final newExpense = RecurringExpense(
                            id: expense?.id,
                            name: nameController.text,
                            amount: amount,
                            category: selectedCategory!,
                            frequency: selectedFrequency,
                            dueDay: selectedDueDay,
                            startDate: expense?.startDate ?? DateTime.now(),
                            paidDates: expense?.paidDates ?? [],
                            notes: notesController.text.isEmpty ? null : notesController.text,
                          );
                          
                          if (isEdit) {
                            await _service.updateRecurringExpense(newExpense);
                          } else {
                            await _service.addRecurringExpense(newExpense);
                          }
                          
                          _loadExpenses();
                          Navigator.pop(context);
                          
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(isEdit ? 'Expense updated' : 'Recurring expense added')),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF667EEA).withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Text(
                            isEdit ? 'Update' : 'Add Recurring Expense',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller,
    String hint,
    bool isDark, {
    bool isAmount = false,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white70 : const Color(0xFF374151),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: controller,
            keyboardType: isAmount ? TextInputType.number : TextInputType.text,
            maxLines: maxLines,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1F2937),
              fontSize: 16,
            ),
            decoration: InputDecoration(
              prefixText: isAmount ? '₹ ' : null,
              prefixStyle: TextStyle(
                color: isDark ? Colors.white70 : const Color(0xFF6B7280),
                fontSize: 16,
              ),
              hintText: hint,
              hintStyle: TextStyle(
                color: isDark ? Colors.white24 : Colors.grey.shade400,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }

  void _showHelpDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E30) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.repeat_rounded, color: Color(0xFFF59E0B), size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Recurring Expenses',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Track bills and subscriptions that repeat regularly.',
                style: TextStyle(
                  color: isDark ? Colors.white70 : const Color(0xFF6B7280),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              _helpItem(
                isDark,
                '📅',
                'Add Recurring Expenses',
                'Tap + to add subscriptions (Netflix, Spotify), bills (electricity, phone), EMIs, rent, or insurance payments.',
              ),
              const SizedBox(height: 16),
              _helpItem(
                isDark,
                '🔄',
                'Set Frequency',
                'Choose how often: Daily, Weekly, Monthly, or Yearly. The app tracks when each is due.',
              ),
              const SizedBox(height: 16),
              _helpItem(
                isDark,
                '✅',
                'Mark as Paid',
                'When you pay a bill, mark it as paid. It will automatically reset for the next due date.',
              ),
              const SizedBox(height: 16),
              _helpItem(
                isDark,
                '🔔',
                'Status Colors',
                '🔴 Due Today/Overdue • 🟡 Due Soon (3 days) • 🔵 Upcoming • 🟢 Paid',
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_outline, color: Color(0xFF3B82F6), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Great for: Netflix, Rent, EMIs, Insurance, Gym membership, etc.',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : const Color(0xFF374151),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!', style: TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _helpItem(bool isDark, String emoji, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F0F1E) : const Color(0xFFF8F9FC),
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            expandedHeight: 120,
            floating: false,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.help_outline, color: Colors.white),
                onPressed: () => _showHelpDialog(context, isDark),
              ),
              IconButton(
                icon: Icon(
                  _showInactive ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() => _showInactive = !_showInactive);
                  _loadExpenses();
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark 
                        ? [const Color(0xFF1A1A2E), const Color(0xFF16213E)]
                        : [const Color(0xFF667EEA), const Color(0xFF764BA2)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Text(
                          'Recurring Expenses',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ).animate().fadeIn(duration: 500.ms),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary card
                  _buildSummaryCard(isDark),
                  const SizedBox(height: 20),
                  
                  // Alert section for overdue/due today
                  _buildAlertSection(isDark),
                  
                  // Add button
                  _buildAddButton(isDark),
                  const SizedBox(height: 20),
                  
                  // Expense list
                  if (_expenses.isEmpty)
                    _buildEmptyState(isDark)
                  else
                    ..._expenses.asMap().entries.map((entry) {
                      final index = entry.key;
                      final expense = entry.value;
                      return _buildExpenseCard(expense, isDark, index);
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(bool isDark) {
    final monthlyTotal = _service.getMonthlyTotal();
    final yearlyTotal = _service.getYearlyTotal();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark 
              ? [const Color(0xFF1E1E30), const Color(0xFF252540)]
              : [Colors.white, const Color(0xFFF8F9FC)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.3) : Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monthly',
                  style: TextStyle(
                    color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatCurrency(monthlyTotal),
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 50,
            color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Yearly',
                    style: TextStyle(
                      color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatCurrency(yearlyTotal),
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms, duration: 500.ms).slideY(begin: 0.1);
  }

  Widget _buildAlertSection(bool isDark) {
    final overdue = _service.getOverdue();
    final dueToday = _service.getDueToday();
    
    if (overdue.isEmpty && dueToday.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: overdue.isNotEmpty
              ? [const Color(0xFFDC2626), const Color(0xFFEF4444)]
              : [const Color(0xFFF59E0B), const Color(0xFFFBBF24)],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  overdue.isNotEmpty ? 'Overdue Payments!' : 'Payments Due Today',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  overdue.isNotEmpty 
                      ? '${overdue.length} payment(s) overdue'
                      : '${dueToday.length} payment(s) due today',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).shake(delay: 500.ms, duration: 500.ms, hz: 2);
  }

  Widget _buildAddButton(bool isDark) {
    return GestureDetector(
      onTap: () => _showAddEditSheet(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF667EEA).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text(
              'Add Recurring Expense',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 150.ms, duration: 400.ms);
  }

  Widget _buildExpenseCard(RecurringExpense expense, bool isDark, int index) {
    final status = expense.getStatus();
    final statusColor = _getStatusColor(status);
    final nextDue = expense.getNextDueDate();
    final daysUntil = expense.getDaysUntilDue();
    
    return Dismissible(
      key: Key(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete'),
            content: Text('Delete "${expense.name}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ?? false;
      },
      onDismissed: (direction) async {
        await _service.deleteRecurringExpense(expense.id);
        _loadExpenses();
      },
      child: GestureDetector(
        onTap: () => _showAddEditSheet(expense: expense),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E30) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: status == RecurringExpenseStatus.overdue
                  ? const Color(0xFFDC2626).withOpacity(0.5)
                  : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
              width: status == RecurringExpenseStatus.overdue ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Category icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getCategoryIcon(expense.category),
                  color: statusColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.name,
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            status.label,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          status == RecurringExpenseStatus.paid
                              ? 'Paid this cycle'
                              : daysUntil == 0 
                                  ? 'Due today'
                                  : daysUntil < 0
                                      ? '${-daysUntil} days overdue'
                                      : 'Due ${DateFormat('MMM d').format(nextDue)}',
                          style: TextStyle(
                            color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Amount and action
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatCurrency(expense.amount),
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    expense.frequency.label,
                    style: TextStyle(
                      color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                      fontSize: 11,
                    ),
                  ),
                  if (status != RecurringExpenseStatus.paid && status != RecurringExpenseStatus.inactive)
                    GestureDetector(
                      onTap: () async {
                        await _service.markAsPaid(expense.id, expense.getNextDueDate());
                        _loadExpenses();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${expense.name} marked as paid')),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Mark Paid',
                          style: TextStyle(
                            color: Color(0xFF10B981),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate(delay: Duration(milliseconds: 50 * index))
        .fadeIn(duration: 300.ms)
        .slideX(begin: 0.05);
  }

  Widget _buildEmptyState(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E30) : const Color(0xFFF3F4F6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.repeat_rounded,
              color: isDark ? Colors.white24 : const Color(0xFFD1D5DB),
              size: 36,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No recurring expenses',
            style: TextStyle(
              color: isDark ? Colors.white60 : const Color(0xFF6B7280),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Add subscriptions, EMIs, or recurring bills',
            style: TextStyle(
              color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
              fontSize: 13,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms);
  }
}
