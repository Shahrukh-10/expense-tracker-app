import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';

class TransactionDetailScreen extends StatefulWidget {
  final Expense expense;
  
  const TransactionDetailScreen({Key? key, required this.expense}) : super(key: key);

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  late TextEditingController _paidToController;
  late TextEditingController _paidFromController;
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  late String _selectedCategory;
  bool _hasChanges = false;
  
  final List<String> _categories = [
    'Food',
    'Transport',
    'Utilities',
    'Entertainment',
    'Medical',
    'Shopping',
    'Bills',
    'Transfer',
    'Salary',
    'Income',
    'Other',
  ];
  
  final Map<String, IconData> _categoryIcons = {
    'Food': Icons.restaurant,
    'Transport': Icons.directions_car,
    'Utilities': Icons.lightbulb,
    'Entertainment': Icons.movie,
    'Medical': Icons.medical_services,
    'Shopping': Icons.shopping_bag,
    'Bills': Icons.receipt_long,
    'Transfer': Icons.swap_horiz,
    'Salary': Icons.account_balance_wallet,
    'Income': Icons.trending_up,
    'Other': Icons.category,
  };
  
  final Map<String, Color> _categoryColors = {
    'Food': const Color(0xFFF97316),
    'Transport': const Color(0xFF3B82F6),
    'Utilities': const Color(0xFFEAB308),
    'Entertainment': const Color(0xFFEC4899),
    'Medical': const Color(0xFFEF4444),
    'Shopping': const Color(0xFF8B5CF6),
    'Bills': const Color(0xFF6366F1),
    'Transfer': const Color(0xFF14B8A6),
    'Salary': const Color(0xFF22C55E),
    'Income': const Color(0xFF22C55E),
    'Other': const Color(0xFF64748B),
  };

  @override
  void initState() {
    super.initState();
    _paidToController = TextEditingController(text: widget.expense.description);
    _paidFromController = TextEditingController(text: widget.expense.paymentMethod);
    _amountController = TextEditingController(text: widget.expense.amount.toStringAsFixed(2));
    _noteController = TextEditingController(text: widget.expense.note ?? '');
    _selectedCategory = widget.expense.category;
    
    if (!_categories.contains(_selectedCategory)) {
      _selectedCategory = 'Other';
    }
  }

  @override
  void dispose() {
    _paidToController.dispose();
    _paidFromController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }
  
  void _checkChanges() {
    final hasChanges = _paidToController.text != widget.expense.description ||
        _paidFromController.text != widget.expense.paymentMethod ||
        _amountController.text != widget.expense.amount.toStringAsFixed(2) ||
        _selectedCategory != widget.expense.category ||
        _noteController.text != (widget.expense.note ?? '');
    
    if (hasChanges != _hasChanges) {
      setState(() => _hasChanges = hasChanges);
    }
  }

  Future<void> _saveChanges() async {
    final amount = double.tryParse(_amountController.text) ?? widget.expense.amount;
    final provider = context.read<ExpenseProvider>();
    
    // If category changed, use the special method that triggers learning
    final categoryChanged = _selectedCategory != widget.expense.category;
    if (categoryChanged) {
      await provider.updateExpenseCategory(widget.expense.id, _selectedCategory);
    }
    
    // Update the note if changed
    final noteChanged = _noteController.text.trim() != (widget.expense.note ?? '');
    if (noteChanged) {
      await provider.updateExpenseNote(widget.expense.id, 
          _noteController.text.trim().isEmpty ? null : _noteController.text.trim());
    }
    
    // Update other fields
    final updatedExpense = Expense(
      id: widget.expense.id,
      description: _paidToController.text.trim(),
      amount: amount,
      category: _selectedCategory,  // Already updated via updateExpenseCategory if changed
      date: widget.expense.date,
      paymentMethod: _paidFromController.text.trim(),
      status: widget.expense.status,
      source: widget.expense.source,
      aiAnalysis: widget.expense.aiAnalysis,
      rawMessage: widget.expense.rawMessage,
      isBillable: widget.expense.isBillable,
      transactionId: widget.expense.transactionId,
      senderName: widget.expense.senderName,
      bankName: widget.expense.bankName,
      accountNumber: widget.expense.accountNumber,
      transactionType: widget.expense.transactionType,
      isInactive: widget.expense.isInactive,
      inactiveReason: widget.expense.inactiveReason,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      comment: widget.expense.comment,
    );
    
    await provider.updateExpense(updatedExpense);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(categoryChanged 
                  ? 'Updated! Category saved for future.' 
                  : 'Transaction updated!'),
            ],
          ),
          backgroundColor: const Color(0xFF22C55E),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final categoryColor = _categoryColors[_selectedCategory] ?? const Color(0xFF6366F1);
    final isCredit = widget.expense.isCredit;
    final amountColor = isCredit ? const Color(0xFF22C55E) : const Color(0xFFEF4444);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: amountColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Icon(
              isCredit ? Icons.arrow_downward : Icons.arrow_upward,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              isCredit ? 'Credit' : 'Debit',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          if (_hasChanges)
            TextButton.icon(
              onPressed: _saveChanges,
              icon: const Icon(Icons.save, color: Colors.white, size: 20),
              label: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with amount
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    amountColor,
                    amountColor.withOpacity(0.8),
                  ],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                      color: Colors.white,
                      size: 40,
                    ),
                  ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                  const SizedBox(height: 16),
                  Text(
                    '${isCredit ? '+' : '-'}₹${widget.expense.amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.3),
                  const SizedBox(height: 8),
                  // Bank & Account info
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.account_balance, color: Colors.white, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          '${widget.expense.bankName} ${widget.expense.accountNumber}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                ],
              ),
            ),
            
            // Original SMS Message
            if (widget.expense.rawMessage.isNotEmpty)
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: amountColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.sms, color: amountColor, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Original SMS',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDark ? const Color(0xFF475569) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Text(
                        widget.expense.rawMessage,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2),
            
            // Edit Form
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transaction Details',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  _buildFormField(
                    label: isCredit ? 'Received From' : 'Paid To',
                    controller: _paidToController,
                    icon: Icons.person,
                    isDark: isDark,
                    onChanged: (_) => _checkChanges(),
                  ),
                  const SizedBox(height: 16),
                  
                  _buildFormField(
                    label: 'Payment Method',
                    controller: _paidFromController,
                    icon: Icons.payment,
                    isDark: isDark,
                    onChanged: (_) => _checkChanges(),
                  ),
                  const SizedBox(height: 16),
                  
                  _buildFormField(
                    label: 'Amount (₹)',
                    controller: _amountController,
                    icon: Icons.currency_rupee,
                    isDark: isDark,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _checkChanges(),
                  ),
                  const SizedBox(height: 16),
                  
                  _buildCategoryDropdown(isDark),
                  const SizedBox(height: 16),
                  
                  // Note/Reason Field
                  _buildNoteField(isDark),
                  const SizedBox(height: 24),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _hasChanges ? _saveChanges : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _hasChanges ? categoryColor : Colors.grey,
                        foregroundColor: Colors.white,
                        elevation: _hasChanges ? 4 : 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(_hasChanges ? Icons.save : Icons.check, size: 22),
                          const SizedBox(width: 10),
                          Text(
                            _hasChanges ? 'Save Changes' : 'No Changes',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 300.ms, duration: 500.ms).slideY(begin: 0.2),
            
            // Transaction Info
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B).withOpacity(0.5) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Column(
                children: [
                  _buildInfoRow('Type', isCredit ? 'Credit (+)' : 'Debit (-)', isDark, 
                      valueColor: amountColor),
                  const SizedBox(height: 10),
                  _buildInfoRow('Bank', widget.expense.bankName, isDark),
                  const SizedBox(height: 10),
                  _buildInfoRow('Account', widget.expense.accountNumber, isDark),
                  const SizedBox(height: 10),
                  _buildInfoRow('Transaction ID', widget.expense.transactionId ?? 'N/A', isDark),
                  const SizedBox(height: 10),
                  _buildInfoRow('Status', widget.expense.status, isDark),
                  const SizedBox(height: 10),
                  _buildInfoRow('Source', widget.expense.source, isDark),
                  const SizedBox(height: 10),
                  _buildInfoRow('Date', _formatDate(widget.expense.date), isDark),
                  if (widget.expense.note != null && widget.expense.note!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    const Divider(),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Note',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.expense.note!,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              fontStyle: FontStyle.italic,
                              color: isDark ? const Color(0xFF8B5CF6) : const Color(0xFF6366F1),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ).animate().fadeIn(delay: 400.ms, duration: 500.ms),
          ],
        ),
      ),
    );
  }
  
  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool isDark,
    TextInputType keyboardType = TextInputType.text,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: TextStyle(
            color: isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              color: isDark ? const Color(0xFF818CF8) : const Color(0xFF6366F1),
              size: 20,
            ),
            filled: true,
            fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark ? const Color(0xFF818CF8) : const Color(0xFF6366F1),
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildCategoryDropdown(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCategory,
              isExpanded: true,
              dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: isDark ? const Color(0xFF818CF8) : const Color(0xFF6366F1),
              ),
              items: _categories.map((category) {
                final color = _categoryColors[category] ?? const Color(0xFF6366F1);
                return DropdownMenuItem(
                  value: category,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          _categoryIcons[category] ?? Icons.category,
                          color: color,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        category,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                  _checkChanges();
                }
              },
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildNoteField(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Note',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Optional',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF8B5CF6),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF8B5CF6).withOpacity(0.1),
                const Color(0xFFEC4899).withOpacity(0.1),
              ],
            ),
          ),
          child: TextField(
            controller: _noteController,
            maxLines: 3,
            onChanged: (_) => _checkChanges(),
            style: TextStyle(
              color: isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: 'Why this expense? (e.g., "Birthday gift for mom")',
              hintStyle: TextStyle(
                color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                fontWeight: FontWeight.w400,
                fontSize: 14,
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 12, right: 8, bottom: 40),
                child: Icon(
                  Icons.edit_note_rounded,
                  color: const Color(0xFF8B5CF6),
                  size: 24,
                ),
              ),
              filled: true,
              fillColor: isDark 
                  ? const Color(0xFF0F172A).withOpacity(0.8) 
                  : Colors.white.withOpacity(0.8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: const Color(0xFF8B5CF6).withOpacity(0.3),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFF8B5CF6),
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '💡 Add context to remember why you made this expense',
          style: TextStyle(
            fontSize: 11,
            color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }
  
  Widget _buildInfoRow(String label, String value, bool isDark, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor ?? (isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155)),
          ),
        ),
      ],
    );
  }
  
  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final hour = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
    final ampm = date.hour >= 12 ? 'PM' : 'AM';
    return '${date.day} ${months[date.month - 1]} ${date.year}, ${hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} $ampm';
  }
}
