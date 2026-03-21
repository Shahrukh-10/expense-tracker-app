import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../models/expense_model.dart';
import '../widgets/animated_number.dart';
import '../widgets/glass/glass_card.dart';
import '../widgets/animated/liquid_background.dart';
import '../utils/page_transitions.dart';
import 'ai_insights_screen.dart';
import 'dart:math' as math;

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> with TickerProviderStateMixin {
  String _selectedPeriod = 'Month';
  String _selectedAccount = 'All'; // Account filter: All, or specific account
  int _currentChartPage = 0;
  late PageController _chartPageController;
  late AnimationController _animController;
  DateTime? _startDate;
  DateTime? _endDate;
  int? _touchedPieIndex;
  int? _touchedBarIndex;

  @override
  void initState() {
    super.initState();
    _chartPageController = PageController();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animController.forward();
    _setDefaultDates();
  }

  void _setDefaultDates() {
    final now = DateTime.now();
    switch (_selectedPeriod) {
      case 'Week':
        _startDate = now.subtract(const Duration(days: 7));
        _endDate = now;
        break;
      case 'Month':
        _startDate = DateTime(now.year, now.month, 1);
        _endDate = now;
        break;
      case 'Year':
        _startDate = DateTime(now.year, 1, 1);
        _endDate = now;
        break;
      case 'Custom':
        // Keep existing dates for custom
        break;
      default:
        _startDate = null;
        _endDate = null;
        break;
    }
  }

  @override
  void dispose() {
    _chartPageController.dispose();
    _animController.dispose();
    super.dispose();
  }

  String _formatCurrency(double amount) {
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: amount % 1 == 0 ? 0 : 2,
    );
    return formatter.format(amount);
  }

  String _formatCurrencyFull(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: amount % 1 == 0 ? 0 : 2,
    );
    return formatter.format(amount);
  }

  List<Expense> _getFilteredExpenses(ExpenseProvider provider) {
    return provider.allExpenses.where((e) {
      // Date filter
      if (_startDate != null && _endDate != null) {
        if (!e.date.isAfter(_startDate!.subtract(const Duration(days: 1))) ||
            !e.date.isBefore(_endDate!.add(const Duration(days: 1)))) {
          return false;
        }
      }
      // Account filter
      if (_selectedAccount != 'All') {
        if (e.accountNumber != _selectedAccount) {
          return false;
        }
      }
      return true;
    }).toList();
  }
  
  List<String> _getAvailableAccounts(ExpenseProvider provider) {
    final accounts = provider.allExpenses
        .map((e) => e.accountNumber)
        .where((acc) => acc.isNotEmpty && acc != 'XXXX')
        .toSet()
        .toList();
    accounts.sort();
    return accounts;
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
                        Row(
                          children: [
                            const Text(
                              'Analytics',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'AI',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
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
              child: Consumer<ExpenseProvider>(
                builder: (context, provider, _) {
                  final expenses = _getFilteredExpenses(provider);
                  
                  final availableAccounts = _getAvailableAccounts(provider);
                  
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // AI Insights Button
                      _buildAIInsightsButton(isDark),
                      const SizedBox(height: 16),
                      
                      // Period Selector
                      _buildPeriodSelector(isDark),
                      const SizedBox(height: 12),
                      
                      // Account Filter
                      if (availableAccounts.isNotEmpty)
                        _buildAccountFilter(availableAccounts, isDark),
                      const SizedBox(height: 20),
                      
                      // Summary Cards with animated numbers
                      _buildSummaryCards(expenses, isDark),
                      const SizedBox(height: 24),
                      
                      // Charts Carousel
                      _buildChartCarousel(expenses, isDark),
                      const SizedBox(height: 24),
                      
                      // Category Breakdown
                      _buildCategoryList(expenses, isDark),
                      const SizedBox(height: 24),
                      
                      // Spending Heatmap
                      _buildSpendingHeatmap(expenses, isDark),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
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
        children: ['Week', 'Month', 'Year'].map((period) {
          final isSelected = _selectedPeriod == period;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedPeriod = period;
                  _setDefaultDates();
                });
                _animController.reset();
                _animController.forward();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  gradient: isSelected ? const LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  ) : null,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isSelected ? [
                    BoxShadow(
                      color: const Color(0xFF667EEA).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ] : null,
                ),
                child: Text(
                  period,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected 
                        ? Colors.white 
                        : (isDark ? Colors.white60 : const Color(0xFF6B7280)),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
  
  Widget _buildAIInsightsButton(bool isDark) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        PageTransitions.slideUp(page: const AIInsightsScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF667EEA).withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AI Insights',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Get smart spending analysis & recommendations',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1);
  }
  
  void _showCustomDatePicker(bool isDark) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null 
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : DateTimeRange(
              start: DateTime.now().subtract(const Duration(days: 30)),
              end: DateTime.now(),
            ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark 
                ? const ColorScheme.dark(
                    primary: Color(0xFF667EEA),
                    onPrimary: Colors.white,
                    surface: Color(0xFF1E1E30),
                    onSurface: Colors.white,
                  )
                : const ColorScheme.light(
                    primary: Color(0xFF667EEA),
                    onPrimary: Colors.white,
                  ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() {
        _selectedPeriod = 'Custom';
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _animController.reset();
      _animController.forward();
    }
  }
  
  Widget _buildAccountFilter(List<String> accounts, bool isDark) {
    final allAccounts = ['All', ...accounts];
    
    return Container(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: allAccounts.length,
        itemBuilder: (context, index) {
          final account = allAccounts[index];
          final isSelected = _selectedAccount == account;
          final displayName = account == 'All' ? 'All Accounts' : 'Acc ${account.substring(math.max(0, account.length - 4))}';
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedAccount = account;
              });
              _animController.reset();
              _animController.forward();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(right: 10, left: index == 0 ? 0 : 0),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: isSelected 
                    ? const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)])
                    : null,
                color: isSelected ? null : (isDark ? const Color(0xFF1E1E30) : Colors.white),
                borderRadius: BorderRadius.circular(20),
                border: isSelected ? null : Border.all(
                  color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                ),
                boxShadow: isSelected ? [
                  BoxShadow(
                    color: const Color(0xFF10B981).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ] : null,
              ),
              child: Center(
                child: Text(
                  displayName,
                  style: TextStyle(
                    color: isSelected 
                        ? Colors.white 
                        : (isDark ? Colors.white70 : const Color(0xFF6B7280)),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ),
          );
        },
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 100.ms);
  }

  Widget _buildSummaryCards(List<Expense> expenses, bool isDark) {
    double totalCredits = 0;
    double totalDebits = 0;
    for (var e in expenses) {
      if (e.isCredit) {
        totalCredits += e.amount;
      } else {
        totalDebits += e.amount;
      }
    }
    final netBalance = totalCredits - totalDebits;

    return Column(
      children: [
        // Main balance card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark 
                  ? [const Color(0xFF1E1E30), const Color(0xFF252540)]
                  : [Colors.white, const Color(0xFFF8F9FC)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black.withOpacity(0.3) : Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Net Balance',
                    style: TextStyle(
                      color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: (netBalance >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444)).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          netBalance >= 0 ? Icons.trending_up : Icons.trending_down,
                          color: netBalance >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          netBalance >= 0 ? 'Surplus' : 'Deficit',
                          style: TextStyle(
                            color: netBalance >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AnimatedAmount(
                amount: netBalance,
                isPositive: netBalance >= 0,
                duration: const Duration(milliseconds: 1500),
              ),
              const SizedBox(height: 4),
              Text(
                '${expenses.length} transactions',
                style: TextStyle(
                  color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 100.ms, duration: 500.ms).slideY(begin: 0.1),
        
        const SizedBox(height: 12),
        
        // Income / Expense cards
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Income',
                totalCredits,
                const Color(0xFF10B981),
                Icons.arrow_downward_rounded,
                isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Expenses',
                totalDebits,
                const Color(0xFFEF4444),
                Icons.arrow_upward_rounded,
                isDark,
              ),
            ),
          ],
        ).animate().fadeIn(delay: 200.ms, duration: 500.ms).slideY(begin: 0.1),
      ],
    );
  }

  Widget _buildStatCard(String title, double amount, Color color, IconData icon, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 14),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AnimatedNumber(
              value: amount,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              duration: const Duration(milliseconds: 1200),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCarousel(List<Expense> expenses, bool isDark) {
    final chartTitles = ['Category Breakdown', 'Spending Trend', 'Monthly Comparison', 'Income vs Expense'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Visual Insights',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              children: List.generate(4, (index) {
                return Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(left: 6),
                  decoration: BoxDecoration(
                    color: _currentChartPage == index
                        ? const Color(0xFF667EEA)
                        : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
                    shape: BoxShape.circle,
                  ),
                );
              }),
            ),
          ],
        ).animate().fadeIn(delay: 250.ms, duration: 400.ms),
        
        const SizedBox(height: 16),
        
        SizedBox(
          height: 320,
          child: PageView(
            controller: _chartPageController,
            onPageChanged: (index) => setState(() => _currentChartPage = index),
            children: [
              _buildPieChart(expenses, isDark),
              _buildLineChart(expenses, isDark),
              _buildBarChart(expenses, isDark),
              _buildDonutChart(expenses, isDark),
            ],
          ),
        ).animate().fadeIn(delay: 300.ms, duration: 600.ms).slideY(begin: 0.1),
      ],
    );
  }

  Widget _buildPieChart(List<Expense> expenses, bool isDark) {
    final debitExpenses = expenses.where((e) => e.isDebit).toList();
    final categoryTotals = <String, double>{};
    
    for (var e in debitExpenses) {
      categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;
    }
    
    if (categoryTotals.isEmpty) {
      return _buildEmptyChartState('No expense data', isDark);
    }
    
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = categoryTotals.values.fold(0.0, (a, b) => a + b);
    
    final colors = [
      const Color(0xFFF59E0B),
      const Color(0xFF8B5CF6),
      const Color(0xFF3B82F6),
      const Color(0xFFEF4444),
      const Color(0xFFEC4899),
      const Color(0xFF10B981),
      const Color(0xFF06B6D4),
      const Color(0xFF6366F1),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Category Breakdown',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1F2937),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: PieChart(
                    PieChartData(
                      pieTouchData: PieTouchData(
                        touchCallback: (FlTouchEvent event, pieTouchResponse) {
                          setState(() {
                            if (!event.isInterestedForInteractions ||
                                pieTouchResponse == null ||
                                pieTouchResponse.touchedSection == null) {
                              _touchedPieIndex = -1;
                              return;
                            }
                            _touchedPieIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                          });
                        },
                      ),
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      sections: sortedCategories.take(colors.length).toList().asMap().entries.map((entry) {
                        final index = entry.key;
                        final category = entry.value;
                        final isTouched = index == _touchedPieIndex;
                        final percentage = (category.value / total * 100);
                        
                        return PieChartSectionData(
                          color: colors[index],
                          value: category.value,
                          title: isTouched ? '${percentage.toStringAsFixed(1)}%' : '',
                          radius: isTouched ? 60 : 50,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: sortedCategories.take(5).toList().asMap().entries.map((entry) {
                        final index = entry.key;
                        final category = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: colors[index % colors.length],
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  category.key,
                                  style: TextStyle(
                                    color: isDark ? Colors.white70 : const Color(0xFF4B5563),
                                    fontSize: 11,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart(List<Expense> expenses, bool isDark) {
    final debitExpenses = expenses.where((e) => e.isDebit).toList();
    
    if (debitExpenses.isEmpty) {
      return _buildEmptyChartState('No expense data', isDark);
    }
    
    // Group by day
    final dailyTotals = <DateTime, double>{};
    for (var e in debitExpenses) {
      final day = DateTime(e.date.year, e.date.month, e.date.day);
      dailyTotals[day] = (dailyTotals[day] ?? 0) + e.amount;
    }
    
    final sortedDays = dailyTotals.keys.toList()..sort();
    if (sortedDays.length < 2) {
      return _buildEmptyChartState('Need more data', isDark);
    }
    
    // Take last 7-30 days based on period
    final days = _selectedPeriod == 'Week' 
        ? sortedDays.take(7).toList()
        : sortedDays.take(30).toList();
    
    final spots = days.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), dailyTotals[entry.value]!);
    }).toList();
    
    final maxY = dailyTotals.values.fold(0.0, (a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Spending Trend',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1F2937),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 16, bottom: 8),
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxY / 4,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: (days.length / 5).ceil().toDouble(),
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < days.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                DateFormat('d').format(days[index]),
                                style: TextStyle(
                                  color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                                  fontSize: 10,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        interval: maxY / 4,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            _formatCurrency(value),
                            style: TextStyle(
                              color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                      ),
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF667EEA).withOpacity(0.3),
                            const Color(0xFF764BA2).withOpacity(0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(List<Expense> expenses, bool isDark) {
    final debitExpenses = expenses.where((e) => e.isDebit).toList();
    
    if (debitExpenses.isEmpty) {
      return _buildEmptyChartState('No expense data', isDark);
    }
    
    // Group by month
    final monthlyTotals = <String, double>{};
    for (var e in debitExpenses) {
      final month = DateFormat('MMM').format(e.date);
      monthlyTotals[month] = (monthlyTotals[month] ?? 0) + e.amount;
    }
    
    final months = monthlyTotals.keys.toList();
    final maxY = monthlyTotals.values.fold(0.0, (a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Monthly Comparison',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1F2937),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 16, bottom: 8),
              child: BarChart(
                BarChartData(
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      tooltipBgColor: isDark ? const Color(0xFF2D2D44) : Colors.white,
                      tooltipRoundedRadius: 8,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          _formatCurrencyFull(rod.toY),
                          TextStyle(
                            color: isDark ? Colors.white : const Color(0xFF1F2937),
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                    touchCallback: (FlTouchEvent event, barTouchResponse) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            barTouchResponse == null ||
                            barTouchResponse.spot == null) {
                          _touchedBarIndex = -1;
                          return;
                        }
                        _touchedBarIndex = barTouchResponse.spot!.touchedBarGroupIndex;
                      });
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < months.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                months[index],
                                style: TextStyle(
                                  color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                                  fontSize: 10,
                                  fontWeight: _touchedBarIndex == index ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        interval: maxY / 4,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            _formatCurrency(value),
                            style: TextStyle(
                              color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxY / 4,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  barGroups: months.asMap().entries.map((entry) {
                    final index = entry.key;
                    final month = entry.value;
                    final isTouched = index == _touchedBarIndex;
                    
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: monthlyTotals[month]!,
                          width: isTouched ? 20 : 16,
                          borderRadius: BorderRadius.circular(4),
                          gradient: LinearGradient(
                            colors: isTouched
                                ? [const Color(0xFF764BA2), const Color(0xFF667EEA)]
                                : [const Color(0xFF667EEA).withOpacity(0.7), const Color(0xFF764BA2).withOpacity(0.7)],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonutChart(List<Expense> expenses, bool isDark) {
    double totalCredits = 0;
    double totalDebits = 0;
    
    for (var e in expenses) {
      if (e.isCredit) {
        totalCredits += e.amount;
      } else {
        totalDebits += e.amount;
      }
    }
    
    if (totalCredits == 0 && totalDebits == 0) {
      return _buildEmptyChartState('No data', isDark);
    }
    
    final total = totalCredits + totalDebits;
    final incomePercent = (totalCredits / total * 100);
    final expensePercent = (totalDebits / total * 100);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Income vs Expense',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1F2937),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 4,
                    centerSpaceRadius: 60,
                    sections: [
                      PieChartSectionData(
                        color: const Color(0xFF10B981),
                        value: totalCredits,
                        title: '${incomePercent.toStringAsFixed(0)}%',
                        radius: 40,
                        titleStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      PieChartSectionData(
                        color: const Color(0xFFEF4444),
                        value: totalDebits,
                        title: '${expensePercent.toStringAsFixed(0)}%',
                        radius: 40,
                        titleStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      _formatCurrency(total),
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('Income', const Color(0xFF10B981), _formatCurrencyFull(totalCredits), isDark),
              const SizedBox(width: 24),
              _buildLegendItem('Expense', const Color(0xFFEF4444), _formatCurrencyFull(totalDebits), isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, String value, bool isDark) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                fontSize: 11,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            Text(
              value,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyChartState(String message, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bar_chart_rounded,
              size: 48,
              color: isDark ? Colors.white24 : const Color(0xFFD1D5DB),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(
                color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryList(List<Expense> expenses, bool isDark) {
    final debitExpenses = expenses.where((e) => e.isDebit).toList();
    final categoryTotals = <String, double>{};
    
    for (var e in debitExpenses) {
      categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;
    }
    
    if (categoryTotals.isEmpty) return const SizedBox.shrink();
    
    final total = categoryTotals.values.fold(0.0, (a, b) => a + b);
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category Details',
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF1F2937),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ).animate().fadeIn(delay: 350.ms, duration: 400.ms),
        const SizedBox(height: 16),
        ...sortedCategories.asMap().entries.map((entry) {
          final index = entry.key;
          final category = entry.value;
          final percentage = category.value / total;
          final color = _getCategoryColor(category.key);
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildCategoryCard(
              category.key,
              category.value,
              percentage,
              color,
              isDark,
            ).animate(delay: Duration(milliseconds: 400 + 50 * index))
                .fadeIn(duration: 400.ms)
                .slideX(begin: 0.05),
          );
        }),
      ],
    );
  }

  Widget _buildCategoryCard(String category, double amount, double percentage, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.15) : Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _getCategoryIcon(category),
                  color: color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category,
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    Text(
                      '${(percentage * 100).toStringAsFixed(1)}% of total',
                      style: TextStyle(
                        color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              AnimatedNumber(
                value: amount,
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                duration: const Duration(milliseconds: 800),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: percentage),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return LinearProgressIndicator(
                  value: value,
                  backgroundColor: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 6,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpendingHeatmap(List<Expense> expenses, bool isDark) {
    final debitExpenses = expenses.where((e) => e.isDebit).toList();
    
    if (debitExpenses.isEmpty) return const SizedBox.shrink();
    
    // Group by day of week
    final dayTotals = <int, double>{};
    for (var e in debitExpenses) {
      final dayOfWeek = e.date.weekday;
      dayTotals[dayOfWeek] = (dayTotals[dayOfWeek] ?? 0) + e.amount;
    }
    
    final maxTotal = dayTotals.values.fold(0.0, (a, b) => a > b ? a : b);
    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Spending by Day',
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF1F2937),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ).animate().fadeIn(delay: 500.ms, duration: 400.ms),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E30) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (index) {
              final dayNum = index + 1;
              final total = dayTotals[dayNum] ?? 0.0;
              final intensity = maxTotal > 0 ? (total / maxTotal) : 0.0;
              
              return Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: intensity),
                    duration: Duration(milliseconds: 800 + index * 100),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Color.lerp(
                            isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                            const Color(0xFFEF4444),
                            value,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: value > 0.5
                              ? Icon(
                                  Icons.local_fire_department_rounded,
                                  color: Colors.white.withOpacity(value),
                                  size: 18,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dayNames[index],
                    style: TextStyle(
                      color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    total > 0 ? _formatCurrency(total) : '-',
                    style: TextStyle(
                      color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                      fontSize: 10,
                    ),
                  ),
                ],
              );
            }),
          ),
        ).animate().fadeIn(delay: 550.ms, duration: 400.ms).slideY(begin: 0.1),
      ],
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food': case 'food & dining': return const Color(0xFFF59E0B);
      case 'shopping': return const Color(0xFF8B5CF6);
      case 'transport': case 'transportation': return const Color(0xFF3B82F6);
      case 'bills': case 'utilities': return const Color(0xFFEF4444);
      case 'entertainment': return const Color(0xFFEC4899);
      case 'health': case 'medical': return const Color(0xFF10B981);
      case 'education': return const Color(0xFF06B6D4);
      case 'transfer': return const Color(0xFF6366F1);
      default: return const Color(0xFF6B7280);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food': case 'food & dining': return Icons.restaurant_rounded;
      case 'shopping': return Icons.shopping_bag_rounded;
      case 'transport': case 'transportation': return Icons.directions_car_rounded;
      case 'bills': case 'utilities': return Icons.receipt_long_rounded;
      case 'entertainment': return Icons.movie_rounded;
      case 'health': case 'medical': return Icons.medical_services_rounded;
      case 'education': return Icons.school_rounded;
      case 'transfer': return Icons.swap_horiz_rounded;
      default: return Icons.category_rounded;
    }
  }
}
