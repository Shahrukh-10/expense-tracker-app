import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../utils/math_expression.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({Key? key}) : super(key: key);

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  late TextEditingController _descriptionController;
  late TextEditingController _amountController;
  String _selectedCategory = 'Food';
  String _selectedPaymentMethod = 'Card';
  bool _useAI = true;
  double? _calculatedAmount; // Stores evaluated expression result
  bool _isExpression = false; // Whether input is a math expression

  final categories = [
    'Food',
    'Transport',
    'Utilities',
    'Entertainment',
    'Medical',
    'Shopping',
    'Bills',
    'Other'
  ];

  final paymentMethods = ['UPI', 'Card', 'Cash', 'Bank Transfer', 'Wallet'];

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController();
    _amountController = TextEditingController();
    _amountController.addListener(_onAmountChanged);
  }

  void _onAmountChanged() {
    final text = _amountController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _calculatedAmount = null;
        _isExpression = false;
      });
      return;
    }

    // Check if it's a math expression
    if (MathExpression.isExpression(text)) {
      final result = MathExpression.evaluate(text);
      setState(() {
        _isExpression = true;
        _calculatedAmount = result;
      });
    } else {
      // Try parsing as a simple number
      final simple = double.tryParse(text);
      setState(() {
        _isExpression = false;
        _calculatedAmount = simple;
      });
    }
  }

  @override
  void dispose() {
    _amountController.removeListener(_onAmountChanged);
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Expense'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Amount input
            _buildAmountInput(),
            const SizedBox(height: 24),

            // Description input
            _buildDescriptionInput(),
            const SizedBox(height: 24),

            // Category selector
            _buildCategorySelector(),
            const SizedBox(height: 24),

            // Payment method selector
            _buildPaymentMethodSelector(),
            const SizedBox(height: 32),

            // Add button
            _buildAddButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Amount',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade900,
              ),
            ),
            // Show calculator hint
            Text(
              '💡 Supports math: 20+3*(9+8)',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _amountController,
          keyboardType: TextInputType.text, // Allow all characters for expressions
          decoration: InputDecoration(
            hintText: '₹0.00 or expression',
            prefixIcon: const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                '₹',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            // Show calculated result as suffix when expression is detected
            suffixIcon: _isExpression && _calculatedAmount != null
                ? Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6366F1).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFF6366F1).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            '= ₹${_calculatedAmount!.toStringAsFixed(_calculatedAmount! == _calculatedAmount!.roundToDouble() ? 0 : 2)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6366F1),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _isExpression && _calculatedAmount != null
                    ? const Color(0xFF6366F1).withOpacity(0.5)
                    : Colors.grey.shade300,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF6366F1),
                width: 2,
              ),
            ),
          ),
        ),
        // Show error if expression is invalid
        if (_isExpression && _calculatedAmount == null && _amountController.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '⚠️ Invalid expression',
              style: TextStyle(
                fontSize: 12,
                color: Colors.red.shade400,
              ),
            ),
          ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2);
  }

  Widget _buildDescriptionInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade900,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _descriptionController,
          maxLines: 2,
          decoration: InputDecoration(
            hintText: 'What did you spend on?',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF6366F1),
                width: 2,
              ),
            ),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2);
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade900,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories.map((category) {
            return FilterChip(
              label: Text(category),
              selected: _selectedCategory == category,
              onSelected: (selected) {
                setState(() => _selectedCategory = category);
              },
              selectedColor: const Color(0xFF6366F1),
              labelStyle: TextStyle(
                color: _selectedCategory == category ? Colors.white : Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
              side: BorderSide(
                color: _selectedCategory == category
                    ? const Color(0xFF6366F1)
                    : Colors.grey.shade300,
              ),
              backgroundColor: Colors.white,
            );
          }).toList(),
        ),
      ],
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2);
  }

  Widget _buildPaymentMethodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Method',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade900,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: paymentMethods.map((method) {
            return FilterChip(
              label: Text(method),
              selected: _selectedPaymentMethod == method,
              onSelected: (selected) {
                setState(() => _selectedPaymentMethod = method);
              },
              selectedColor: const Color(0xFF6366F1),
              labelStyle: TextStyle(
                color: _selectedPaymentMethod == method ? Colors.white : Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
              side: BorderSide(
                color: _selectedPaymentMethod == method
                    ? const Color(0xFF6366F1)
                    : Colors.grey.shade300,
              ),
              backgroundColor: Colors.white,
            );
          }).toList(),
        ),
      ],
    ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.2);
  }

  Widget _buildAIToggle() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.blue),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AI Analysis',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Auto-categorize & validate',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          ),
          Switch(
            value: _useAI,
            onChanged: (value) {
              setState(() => _useAI = value);
            },
            activeColor: Colors.blue,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.2);
  }

  Widget _buildAddButton() {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        // Use calculated amount (from expression) or try parsing directly
        final amount = _calculatedAmount ?? double.tryParse(_amountController.text);
        final isValid = amount != null && amount > 0;
        
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: !isValid
                ? null
                : () async {
                    if (amount == null || amount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter a valid amount')),
                      );
                      return;
                    }

                    if (_useAI) {
                      await provider.addExpenseWithAI(
                        _descriptionController.text.isEmpty
                            ? _selectedCategory
                            : _descriptionController.text,
                        amount,
                        _selectedPaymentMethod,
                      );
                    } else {
                      await provider.addExpenseManual(
                        description: _descriptionController.text.isEmpty
                            ? _selectedCategory
                            : _descriptionController.text,
                        amount: amount,
                        category: _selectedCategory,
                        paymentMethod: _selectedPaymentMethod,
                      );
                    }

                    _descriptionController.clear();
                    _amountController.clear();

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Expense added successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              provider.isLoading ? 'Adding...' : 'Add Expense',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    ).animate().fadeIn(duration: 900.ms).scale();
  }
}
