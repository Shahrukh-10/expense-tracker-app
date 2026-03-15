import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../utils/math_expression.dart';
import '../widgets/glass/glass_card.dart';
import '../widgets/animated/liquid_background.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({Key? key}) : super(key: key);

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  late TextEditingController _descriptionController;
  late TextEditingController _amountController;
  String _selectedCategory = 'Food';
  String _selectedPaymentMethod = 'UPI';
  bool _useAI = true;
  double? _calculatedAmount;
  bool _isExpression = false;
  bool _isDebit = true; // true = expense (debit), false = income (credit)

  final List<int> quickAmounts = [50, 100, 200, 500, 1000, 2000, 5000];

  final Map<String, IconData> categoryIcons = {
    'Food': Icons.restaurant_rounded,
    'Transport': Icons.directions_car_rounded,
    'Utilities': Icons.bolt_rounded,
    'Entertainment': Icons.movie_rounded,
    'Medical': Icons.medical_services_rounded,
    'Shopping': Icons.shopping_bag_rounded,
    'Bills': Icons.receipt_rounded,
    'Groceries': Icons.local_grocery_store_rounded,
    'Travel': Icons.flight_rounded,
    'Education': Icons.school_rounded,
    'Investment': Icons.trending_up_rounded,
    'Other': Icons.more_horiz_rounded,
  };

  final Map<String, Color> categoryColors = {
    'Food': const Color(0xFFFF6B6B),
    'Transport': const Color(0xFF4ECDC4),
    'Utilities': const Color(0xFFFFE66D),
    'Entertainment': const Color(0xFFCC5DE8),
    'Medical': const Color(0xFFFF6B6B),
    'Shopping': const Color(0xFFFF9FF3),
    'Bills': const Color(0xFF54A0FF),
    'Groceries': const Color(0xFF5CD85A),
    'Travel': const Color(0xFFFF9F43),
    'Education': const Color(0xFF5F27CD),
    'Investment': const Color(0xFF10B981),
    'Other': const Color(0xFF95A5A6),
  };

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

    if (MathExpression.isExpression(text)) {
      final result = MathExpression.evaluate(text);
      setState(() {
        _isExpression = true;
        _calculatedAmount = result;
      });
    } else {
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F0F1E) : const Color(0xFFF8F9FC),
      body: LiquidBackground(
        orbCount: 2,
        opacity: isDark ? 0.1 : 0.05,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // App Bar
            SliverAppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              expandedHeight: 120,
              floating: false,
              pinned: true,
              leading: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                    size: 18,
                  ),
                ),
                onPressed: () => Navigator.pop(context),
              ),
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  _isDebit ? 'Add Expense' : 'Add Income',
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: _isDebit
                          ? (isDark
                              ? [const Color(0xFF1A1A2E), const Color(0xFF0F0F1E)]
                              : [const Color(0xFFEF4444).withOpacity(0.1), const Color(0xFFF8F9FC)])
                          : (isDark
                              ? [const Color(0xFF1A2E1A), const Color(0xFF0F1E0F)]
                              : [const Color(0xFF10B981).withOpacity(0.1), const Color(0xFFF8F9FC)]),
                    ),
                  ),
                ),
              ),
            ),
            
            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Expense/Income Toggle
                    _buildTransactionTypeToggle(isDark),
                    const SizedBox(height: 20),
                    
                    // Amount Section
                    _buildAmountSection(isDark),
                    const SizedBox(height: 20),
                    
                    // Quick Amount Buttons
                    _buildQuickAmountButtons(isDark),
                    const SizedBox(height: 24),
                    
                    // Description
                    _buildDescriptionInput(isDark),
                    const SizedBox(height: 24),
                    
                    // Category
                    _buildCategorySelector(isDark),
                    const SizedBox(height: 24),
                    
                    // Payment Method
                    _buildPaymentMethodSelector(isDark),
                    const SizedBox(height: 32),
                    
                    // Add Button
                    _buildAddButton(isDark),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionTypeToggle(bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _isDebit = true);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: _isDebit
                      ? const LinearGradient(colors: [Color(0xFFEF4444), Color(0xFFDC2626)])
                      : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.arrow_upward_rounded,
                      color: _isDebit ? Colors.white : (isDark ? Colors.white54 : const Color(0xFF6B7280)),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Expense',
                      style: TextStyle(
                        color: _isDebit ? Colors.white : (isDark ? Colors.white54 : const Color(0xFF6B7280)),
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _isDebit = false);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: !_isDebit
                      ? const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)])
                      : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.arrow_downward_rounded,
                      color: !_isDebit ? Colors.white : (isDark ? Colors.white54 : const Color(0xFF6B7280)),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Income',
                      style: TextStyle(
                        color: !_isDebit ? Colors.white : (isDark ? Colors.white54 : const Color(0xFF6B7280)),
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1);
  }

  Widget _buildAmountSection(bool isDark) {
    final accentColor = _isDebit ? const Color(0xFFEF4444) : const Color(0xFF10B981);
    
    return GlassCard(
      glowColor: accentColor,
      glowIntensity: 0.2,
      child: Column(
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
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF667EEA).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calculate_rounded, size: 14, color: const Color(0xFF667EEA)),
                    const SizedBox(width: 4),
                    Text(
                      'Math supported',
                      style: TextStyle(
                        fontSize: 10,
                        color: const Color(0xFF667EEA),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.text,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1F2937),
            ),
            decoration: InputDecoration(
              hintText: '0',
              hintStyle: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white24 : const Color(0xFFD1D5DB),
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 4, right: 8),
                child: Text(
                  '₹',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
          
          // Show calculated result for expressions
          if (_isExpression && _calculatedAmount != null)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: accentColor.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.functions_rounded, size: 16, color: accentColor),
                  const SizedBox(width: 8),
                  Text(
                    '= ₹${_calculatedAmount!.toStringAsFixed(_calculatedAmount! == _calculatedAmount!.roundToDouble() ? 0 : 2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
            ),
          
          // Error for invalid expression
          if (_isExpression && _calculatedAmount == null && _amountController.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '⚠️ Invalid expression',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.red.shade400,
                ),
              ),
            ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildQuickAmountButtons(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Amount',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: quickAmounts.map((amount) {
            final isSelected = _amountController.text == amount.toString();
            final color = _isDebit ? const Color(0xFFEF4444) : const Color(0xFF10B981);
            
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  _amountController.text = amount.toString();
                  _calculatedAmount = amount.toDouble();
                  _isExpression = false;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(colors: [color, color.withOpacity(0.8)])
                      : null,
                  color: isSelected ? null : (isDark ? const Color(0xFF1E1E30) : Colors.white),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? color : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
                  ),
                  boxShadow: isSelected
                      ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))]
                      : null,
                ),
                child: Text(
                  '₹${amount >= 1000 ? '${(amount / 1000).toStringAsFixed(amount % 1000 == 0 ? 0 : 1)}K' : amount}',
                  style: TextStyle(
                    color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF6B7280)),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildDescriptionInput(bool isDark) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _descriptionController,
            maxLines: 2,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1F2937),
              fontSize: 15,
            ),
            decoration: InputDecoration(
              hintText: 'What did you spend on?',
              hintStyle: TextStyle(
                color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
              ),
              filled: true,
              fillColor: isDark ? const Color(0xFF16162A) : const Color(0xFFF9FAFB),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(14),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildCategorySelector(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: categoryIcons.keys.map((category) {
            final isSelected = _selectedCategory == category;
            final color = categoryColors[category] ?? const Color(0xFF667EEA);
            final icon = categoryIcons[category] ?? Icons.category_rounded;
            
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedCategory = category);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(colors: [color, color.withOpacity(0.8)])
                      : null,
                  color: isSelected ? null : (isDark ? const Color(0xFF1E1E30) : Colors.white),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? color : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
                  ),
                  boxShadow: isSelected
                      ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      color: isSelected ? Colors.white : color,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      category,
                      style: TextStyle(
                        color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF6B7280)),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    ).animate().fadeIn(delay: 400.ms, duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildPaymentMethodSelector(bool isDark) {
    final methodIcons = {
      'UPI': Icons.qr_code_rounded,
      'Card': Icons.credit_card_rounded,
      'Cash': Icons.money_rounded,
      'Bank Transfer': Icons.account_balance_rounded,
      'Wallet': Icons.account_balance_wallet_rounded,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Method',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: paymentMethods.map((method) {
            final isSelected = _selectedPaymentMethod == method;
            final icon = methodIcons[method] ?? Icons.payment_rounded;
            
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedPaymentMethod = method);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(colors: [Color(0xFF667EEA), Color(0xFF764BA2)])
                      : null,
                  color: isSelected ? null : (isDark ? const Color(0xFF1E1E30) : Colors.white),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF667EEA) : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
                  ),
                  boxShadow: isSelected
                      ? [BoxShadow(color: const Color(0xFF667EEA).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF6B7280)),
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      method,
                      style: TextStyle(
                        color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF6B7280)),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    ).animate().fadeIn(delay: 500.ms, duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildAddButton(bool isDark) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final amount = _calculatedAmount ?? double.tryParse(_amountController.text);
        final isValid = amount != null && amount > 0;
        final buttonColor = _isDebit ? const Color(0xFFEF4444) : const Color(0xFF10B981);
        
        return GestureDetector(
          onTap: !isValid || provider.isLoading
              ? null
              : () async {
                  HapticFeedback.mediumImpact();
                  
                  if (amount == null || amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Please enter a valid amount'),
                        backgroundColor: Colors.red,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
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
                  setState(() {
                    _calculatedAmount = null;
                    _isExpression = false;
                  });

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(
                              _isDebit ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(_isDebit ? 'Expense added!' : 'Income added!'),
                          ],
                        ),
                        backgroundColor: buttonColor,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                    Navigator.pop(context);
                  }
                },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              gradient: isValid && !provider.isLoading
                  ? LinearGradient(colors: [buttonColor, buttonColor.withOpacity(0.8)])
                  : null,
              color: isValid && !provider.isLoading ? null : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(16),
              boxShadow: isValid && !provider.isLoading
                  ? [BoxShadow(color: buttonColor.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (provider.isLoading)
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isValid ? Colors.white : (isDark ? Colors.white38 : const Color(0xFF9CA3AF)),
                      ),
                    ),
                  )
                else
                  Icon(
                    _isDebit ? Icons.remove_circle_outline_rounded : Icons.add_circle_outline_rounded,
                    color: isValid ? Colors.white : (isDark ? Colors.white38 : const Color(0xFF9CA3AF)),
                    size: 22,
                  ),
                const SizedBox(width: 10),
                Text(
                  provider.isLoading 
                      ? 'Adding...' 
                      : (_isDebit ? 'Add Expense' : 'Add Income'),
                  style: TextStyle(
                    color: isValid && !provider.isLoading 
                        ? Colors.white 
                        : (isDark ? Colors.white38 : const Color(0xFF9CA3AF)),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 600.ms, duration: 400.ms).scale(begin: const Offset(0.95, 0.95));
      },
    );
  }
}
