import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../providers/expense_provider.dart';
import '../models/expense_model.dart';
import '../widgets/animated_number.dart';
import '../widgets/daily_limit_progress.dart';
import '../widgets/glass/glass_card.dart';
import '../widgets/premium/premium_transaction_tile.dart';
import '../widgets/premium/premium_streak_card.dart';
import '../services/undo_service.dart';
import '../utils/page_transitions.dart';
import 'sms_import_screen.dart';
import 'transaction_detail_screen.dart';
import 'budget_screen.dart';
import 'recurring_screen.dart';
import 'add_expense_screen.dart';
import 'settings_screen.dart';
import 'analytics_screen.dart';
import 'calendar_screen.dart';
import 'ai_insights_screen.dart';
import 'insights_screen.dart';
import 'comparison_screen.dart';
import 'achievements_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin, WidgetsBindingObserver {
  late DateTime _now;
  bool _showAllTransactions = false;
  bool _isSearchExpanded = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _searchQuery = '';
  String _selectedQuickFilter = 'Month';
  bool _isRefreshing = false;
  DateTime? _lastRefresh;
  
  // Sort and filter state
  String _sortBy = 'date';
  bool _sortAscending = false;
  String _selectedFilterType = 'All'; // All / Income / Expense
  
  // Services
  final UndoService _undoService = UndoService();
  
  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    WidgetsBinding.instance.addObserver(this);
    
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text);
    });
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncQuickFilterWithDateRange();
      _autoRefreshSMS();
    });
  }
  
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _autoRefreshSMS();
    }
  }
  
  Future<void> _autoRefreshSMS() async {
    if (_lastRefresh != null && DateTime.now().difference(_lastRefresh!) < const Duration(seconds: 10)) {
      return;
    }
    
    if (_isRefreshing) return;
    
    setState(() => _isRefreshing = true);
    _lastRefresh = DateTime.now();
    
    try {
      final provider = context.read<ExpenseProvider>();
      final result = await provider.autoDetectSMS();
      final added = result['added'] ?? 0;
      
      if (added > 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text('$added new transaction${added > 1 ? 's' : ''} added!'),
              ],
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      debugPrint('Auto-refresh error: $e');
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }
  
  void _syncQuickFilterWithDateRange() {
    final provider = context.read<ExpenseProvider>();
    if (!provider.hasDateRangeFilter) {
      setState(() => _selectedQuickFilter = 'All');
    }
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: amount % 1 == 0 ? 0 : 2,
    );
    return formatter.format(amount);
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    if (hour < 21) return "Good Evening";
    return "Good Night";
  }
  
  List<Expense> _filterExpenses(List<Expense> expenses) {
    var filtered = expenses;
    
    // Apply type filter
    if (_selectedFilterType == 'Income') {
      filtered = filtered.where((e) => !e.isDebit).toList();
    } else if (_selectedFilterType == 'Expense') {
      filtered = filtered.where((e) => e.isDebit).toList();
    }
    
    // Apply search query
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((e) {
        return e.description.toLowerCase().contains(query) ||
               e.category.toLowerCase().contains(query) ||
               e.bankName.toLowerCase().contains(query) ||
               _formatCurrency(e.amount).contains(query);
      }).toList();
    }
    
    // Apply sort
    filtered.sort((a, b) {
      int result;
      switch (_sortBy) {
        case 'amount':
          result = a.amount.compareTo(b.amount);
          break;
        case 'category':
          result = a.category.compareTo(b.category);
          break;
        case 'date':
        default:
          result = a.date.compareTo(b.date);
          break;
      }
      return _sortAscending ? result : -result;
    });
    
    return filtered;
  }
  
  Future<void> _deleteExpenseWithUndo(BuildContext context, Expense expense) async {
    final provider = context.read<ExpenseProvider>();
    
    // Store for undo
    _undoService.storeDeletedExpense(expense);
    
    // Delete
    await provider.deleteExpense(expense.id);
    
    if (!mounted) return;
    
    // Show undo snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.delete_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Transaction deleted'),
          ],
        ),
        backgroundColor: const Color(0xFF374151),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Undo',
          textColor: const Color(0xFF667EEA),
          onPressed: () async {
            final restored = _undoService.restoreExpense();
            if (restored != null) {
              await provider.addExpense(restored);
            }
          },
        ),
      ),
    );
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _now = DateTime.now();
      _isRefreshing = true;
    });
    
    try {
      final provider = context.read<ExpenseProvider>();
      final result = await provider.autoDetectSMS();
      final added = result['added'] ?? 0;
      
      if (added > 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text('$added new transaction${added > 1 ? 's' : ''} found!'),
              ],
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint('Refresh error: $e');
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  void _applyQuickFilter(String filter) async {
    final provider = context.read<ExpenseProvider>();
    final now = DateTime.now();
    
    setState(() => _selectedQuickFilter = filter);
    
    switch (filter) {
      case 'Week':
        await provider.setDateRange(now.subtract(const Duration(days: 7)), now);
        break;
      case 'Month':
        await provider.setDateRange(DateTime(now.year, now.month, 1), now);
        break;
      case 'Year':
        await provider.setDateRange(DateTime(now.year, 1, 1), now);
        break;
      case 'All':
        await provider.clearDateRange();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    // Background colors based on theme
    final backgroundColor = isDark 
        ? const Color(0xFF0F0F1E) 
        : const Color(0xFFF5F7FF);
    
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: backgroundColor,
      drawer: _buildDrawer(context, isDark),
      body: Stack(
        children: [
          // Glassmorphism gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        const Color(0xFF0F0F1E),
                        const Color(0xFF1A1A2E),
                        const Color(0xFF16213E),
                      ]
                    : [
                        const Color(0xFFF0F4FF),
                        const Color(0xFFF5F0FF),
                        const Color(0xFFF8F9FF),
                      ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
          // Subtle frosted accent blobs (glassmorphism)
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? const Color(0xFF667EEA).withOpacity(0.08)
                    : const Color(0xFF667EEA).withOpacity(0.12),
              ),
            ),
          ),
          Positioned(
            bottom: 200,
            left: -80,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? const Color(0xFF764BA2).withOpacity(0.06)
                    : const Color(0xFF764BA2).withOpacity(0.08),
              ),
            ),
          ),
          // Main content
          RefreshIndicator(
        onRefresh: _handleRefresh,
        color: const Color(0xFF667EEA),
        backgroundColor: isDark ? const Color(0xFF1E1E30) : Colors.white,
        displacement: 60,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Header
            SliverAppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              expandedHeight: 140,
              floating: false,
              pinned: false,
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                background: _buildHeader(context, isDark),
              ),
            ),
            
            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search Bar
                    _buildSearchBar(context, isDark),
                    const SizedBox(height: 16),
                    
                    // Quick Actions
                    _buildQuickActions(context, isDark),
                    const SizedBox(height: 16),
                    
                    // Date Range Selector
                    _buildDateRangeSelector(context, isDark),
                    const SizedBox(height: 16),
                    
                    // Account Pills
                    _buildAccountPills(context, isDark),
                    const SizedBox(height: 20),
                    
                    // Balance Card
                    _buildBalanceCard(context, isDark),
                    
                    // Daily Limit Progress
                    const DailyLimitProgress(),
                    const SizedBox(height: 16),
                    
                    // Dashboard Widgets (Streak + Quick Stats mini-widgets)
                    _buildDashboardWidgets(context, isDark),
                    const SizedBox(height: 16),
                    
                    // Quick Stats
                    _buildQuickStats(context, isDark),
                    const SizedBox(height: 20),
                    
                    // AI Insights Button
                    _buildAIInsightsButton(context, isDark),
                    const SizedBox(height: 12),
                    
                    // Filter Pills (All / Income / Expense)
                    _buildFilterPills(context, isDark),
                    const SizedBox(height: 12),
                    
                    // Import from SMS Button
                    _buildImportButton(context, isDark),
                    const SizedBox(height: 20),
                    
                    // Transactions Header
                    _buildTransactionsHeader(context, isDark),
                    const SizedBox(height: 12),
                    
                    // Transaction List
                    _buildTransactionList(context, isDark),
                  ],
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

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Container(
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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Sync indicator (menu moved to bottom nav)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getGreeting(),
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Your Finances',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                  // Sync button
                  if (_isRefreshing)
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                    )
                  else
                    GestureDetector(
                      onTap: _handleRefresh,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.sync_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('EEEE, MMMM d').format(_now),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, bool isDark) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _isSearchExpanded
              ? const Color(0xFF667EEA)
              : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
          width: _isSearchExpanded ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Icon(
            Icons.search_rounded,
            color: _isSearchExpanded
                ? const Color(0xFF667EEA)
                : (isDark ? Colors.white38 : const Color(0xFF9CA3AF)),
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              onTap: () => setState(() => _isSearchExpanded = true),
              onSubmitted: (_) => setState(() => _isSearchExpanded = false),
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 15,
              ),
              decoration: InputDecoration(
                hintText: 'Search transactions...',
                hintStyle: TextStyle(
                  color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                  fontSize: 15,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (_searchQuery.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchController.clear();
                _searchFocusNode.unfocus();
                setState(() => _isSearchExpanded = false);
              },
              child: Container(
                padding: const EdgeInsets.all(6),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: Color(0xFFEF4444),
                  size: 16,
                ),
              ),
            )
          else
            const SizedBox(width: 16),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickActionButton(
            icon: Icons.savings_rounded,
            label: 'Budget',
            color: const Color(0xFF10B981),
            onTap: () => Navigator.push(context, PageTransitions.slideRight(page: const BudgetScreen())),
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildQuickActionButton(
            icon: Icons.calendar_month_rounded,
            label: 'Calendar',
            color: const Color(0xFFEC4899),
            onTap: () => Navigator.push(context, PageTransitions.slideRight(page: const AnalyticsScreen())),
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildQuickActionButton(
            icon: Icons.repeat_rounded,
            label: 'Recurring',
            color: const Color(0xFF8B5CF6),
            onTap: () => Navigator.push(context, PageTransitions.slideRight(page: const RecurringScreen())),
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildQuickActionButton(
            icon: Icons.sms_rounded,
            label: 'Import',
            color: const Color(0xFF3B82F6),
            onTap: () => Navigator.push(context, PageTransitions.slideUp(page: const SMSImportScreen())),
            isDark: isDark,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangeSelector(BuildContext context, bool isDark) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final hasFilter = provider.hasDateRangeFilter;
        final startDate = provider.dateRangeStart;
        final endDate = provider.dateRangeEnd;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                        final isSelected = _selectedQuickFilter == period;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => _applyQuickFilter(period),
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
                GestureDetector(
                  onTap: () => _showDateRangePicker(context, provider, isDark),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E30) : Colors.white,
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
            
            if (hasFilter && startDate != null && endDate != null) ...[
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
                      '${DateFormat('MMM d').format(startDate)} - ${DateFormat('MMM d, yyyy').format(endDate)}',
                      style: TextStyle(
                        color: isDark ? Colors.white70 : const Color(0xFF667EEA),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () async {
                        await provider.clearDateRange();
                        setState(() => _selectedQuickFilter = 'All');
                      },
                      child: const Icon(Icons.close, color: Color(0xFF667EEA), size: 14),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _showDateRangePicker(BuildContext context, ExpenseProvider provider, bool isDark) async {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final initialStart = provider.dateRangeStart ?? now.subtract(const Duration(days: 30));
    final initialEnd = provider.dateRangeEnd ?? now;
    
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
      builder: (context, child) {
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: const Color(0xFF667EEA),
              onPrimary: Colors.white,
              surface: isDark ? const Color(0xFF1E1E30) : Colors.white,
              onSurface: isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      await provider.setDateRange(picked.start, picked.end);
      setState(() => _selectedQuickFilter = 'Custom');
    }
  }

  Widget _buildAccountPills(BuildContext context, bool isDark) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final accounts = provider.accounts;
        final selected = provider.selectedAccount;
        
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildPill('All Accounts', selected == null, isDark, () => provider.selectAccount(null)),
              ...accounts.map((acc) {
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: _buildPill(
                    acc.displayName,
                    selected == acc,
                    isDark,
                    () => provider.selectAccount(acc),
                    bankColor: _getBankColor(acc.bankName),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPill(String label, bool isSelected, bool isDark, VoidCallback onTap, {Color? bankColor}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          gradient: isSelected ? LinearGradient(
            colors: bankColor != null 
                ? [bankColor, bankColor.withOpacity(0.8)]
                : [const Color(0xFF667EEA), const Color(0xFF764BA2)],
          ) : null,
          color: isSelected ? null : (isDark ? const Color(0xFF1E1E30) : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected 
                ? (bankColor ?? const Color(0xFF667EEA)) 
                : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: (bankColor ?? const Color(0xFF667EEA)).withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (bankColor != null && !isSelected) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: bankColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF6B7280)),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getBankColor(String bankName) {
    switch (bankName.toUpperCase()) {
      case 'ICICI': return const Color(0xFFFF6B00);
      case 'HDFC': return const Color(0xFF004C8F);
      case 'SBI': return const Color(0xFF2196F3);
      case 'AXIS': return const Color(0xFF97144D);
      case 'PNB': return const Color(0xFFE31837);
      case 'KOTAK': return const Color(0xFFED1C24);
      default: return const Color(0xFF667EEA);
    }
  }
  
  Color _getCategoryColor(String? category) {
    switch (category?.toLowerCase()) {
      case 'food':
      case 'food & dining':
        return const Color(0xFFFF6B6B);
      case 'transport':
      case 'transportation':
        return const Color(0xFF4ECDC4);
      case 'shopping':
        return const Color(0xFFFF9FF3);
      case 'entertainment':
        return const Color(0xFFCC5DE8);
      case 'bills':
      case 'utilities':
        return const Color(0xFF54A0FF);
      case 'medical':
      case 'healthcare':
        return const Color(0xFFFF6B6B);
      case 'salary':
      case 'income':
        return const Color(0xFF10B981);
      case 'transfer':
        return const Color(0xFF3B82F6);
      case 'investment':
        return const Color(0xFF10B981);
      case 'groceries':
        return const Color(0xFF5CD85A);
      case 'travel':
        return const Color(0xFFFF9F43);
      case 'education':
        return const Color(0xFF5F27CD);
      default:
        return const Color(0xFF667EEA);
    }
  }

  Widget _buildBalanceCard(BuildContext context, bool isDark) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final summary = provider.getAccountSummary(provider.selectedAccount);
        final netChange = summary['netChange'] as double? ?? 0;
        final totalCredits = summary['totalCredits'] as double? ?? 0;
        final totalDebits = summary['totalDebits'] as double? ?? 0;
        final totalCount = summary['totalCount'] as int? ?? 0;
        final isPositive = netChange >= 0;
        
        final avgTransaction = totalCount > 0 ? (totalCredits + totalDebits) / totalCount : 0.0;
        
        final expenses = provider.accountExpenses.where((e) => e.isDebit).toList();
        final categorySpending = <String, double>{};
        for (var e in expenses) {
          categorySpending[e.category] = (categorySpending[e.category] ?? 0) + e.amount;
        }
        String topCategory = 'None';
        double topAmount = 0;
        categorySpending.forEach((cat, amt) {
          if (amt > topAmount) {
            topAmount = amt;
            topCategory = cat;
          }
        });
        
        return GlassCard(
          margin: const EdgeInsets.only(bottom: 16),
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
                      color: (isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444)).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPositive ? Icons.trending_up : Icons.trending_down,
                          color: isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isPositive ? 'Surplus' : 'Deficit',
                          style: TextStyle(
                            color: isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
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
                amount: netChange,
                isPositive: isPositive,
                duration: const Duration(milliseconds: 2000),
              ),
              const SizedBox(height: 4),
              Text(
                '$totalCount transactions this period',
                style: TextStyle(
                  color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              
              const SizedBox(height: 16),
              Container(height: 1, color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Avg. Transaction',
                          style: TextStyle(
                            color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '₹${_formatAmount(avgTransaction)}',
                            style: TextStyle(
                              color: isDark ? Colors.white : const Color(0xFF1F2937),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Top Spending',
                            style: TextStyle(
                              color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            topCategory,
                            style: TextStyle(
                              color: isDark ? Colors.white : const Color(0xFF1F2937),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
  
  String _formatAmount(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }

  Widget _buildQuickStats(BuildContext context, bool isDark) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final summary = provider.getAccountSummary(provider.selectedAccount);
        final credits = summary['totalCredits'] as double? ?? 0;
        final debits = summary['totalDebits'] as double? ?? 0;
        
        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.arrow_downward_rounded,
                label: 'Income',
                amount: credits,
                color: const Color(0xFF10B981),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.arrow_upward_rounded,
                label: 'Expenses',
                amount: debits,
                color: const Color(0xFFEF4444),
                isDark: isDark,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required double amount,
    required Color color,
    required bool isDark,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                    fontSize: 13,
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
            child: Text(
              _formatCurrency(amount),
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIInsightsButton(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: () => Navigator.push(context, PageTransitions.slideUp(page: const AIInsightsScreen())),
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
              blurRadius: 12,
              offset: const Offset(0, 6),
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
              child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 24),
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
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Get personalized spending analysis',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: Colors.white.withOpacity(0.8), size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionsHeader(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Transactions',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() => _showAllTransactions = !_showAllTransactions);
              },
              child: Text(
                _showAllTransactions ? 'Show Less' : 'View All',
                style: const TextStyle(
                  color: Color(0xFF667EEA),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Sort options row
        Row(
          children: [
            Text(
              'Sort:',
              style: TextStyle(
                color: isDark ? Colors.white54 : const Color(0xFF6B7280),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildSortOption('Date', 'date', isDark),
                    const SizedBox(width: 6),
                    _buildSortOption('Amount', 'amount', isDark),
                    const SizedBox(width: 6),
                    _buildSortOption('Category', 'category', isDark),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            // Ascending/descending toggle
            GestureDetector(
              onTap: () => setState(() => _sortAscending = !_sortAscending),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.08),
                  ),
                ),
                child: Icon(
                  _sortAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                  size: 16,
                  color: const Color(0xFF667EEA),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSortOption(String label, String value, bool isDark) {
    final isSelected = _sortBy == value;
    return GestureDetector(
      onTap: () => setState(() => _sortBy = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF667EEA).withOpacity(0.15)
              : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF667EEA).withOpacity(0.5)
                : (isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.08)),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? const Color(0xFF667EEA)
                : (isDark ? Colors.white60 : const Color(0xFF6B7280)),
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSlidableTransaction(BuildContext context,
    Expense expense,
    ExpenseProvider provider,
    int index,
    bool isDark,
  ) {
    return Slidable(
      key: ValueKey(expense.id),
      startActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (ctx) {
              Navigator.push(
                context,
                PageTransitions.slideRight(
                  page: TransactionDetailScreen(expense: expense),
                ),
              );
            },
            backgroundColor: const Color(0xFF667EEA),
            foregroundColor: Colors.white,
            icon: Icons.edit_rounded,
            label: 'Edit',
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        dismissible: DismissiblePane(
          onDismissed: () => _deleteExpenseWithUndo(context, expense),
        ),
        children: [
          SlidableAction(
            onPressed: (ctx) => _deleteExpenseWithUndo(context, expense),
            backgroundColor: const Color(0xFFEF4444),
            foregroundColor: Colors.white,
            icon: Icons.delete_rounded,
            label: 'Delete',
            borderRadius: const BorderRadius.horizontal(right: Radius.circular(16)),
          ),
        ],
      ),
      child: PremiumTransactionTile(
        title: expense.description,
        amount: expense.amount,
        isExpense: expense.isDebit,
        category: expense.category,
        categoryColor: _getCategoryColor(expense.category),
        dateTime: expense.date,
        paymentMethod: expense.bankName.isNotEmpty ? expense.bankName : null,
        animationIndex: index,
        isActive: !expense.isInactive,
        onTap: () {
          Navigator.push(
            context,
            PageTransitions.slideRight(
              page: TransactionDetailScreen(expense: expense),
            ),
          );
        },
        onLongPress: () => _showMarkInactiveDialog(context, expense, provider),
        onDelete: () => _deleteExpenseWithUndo(context, expense),
      ),
    );
  }

  void _showMarkInactiveDialog(BuildContext context, Expense expense, ExpenseProvider provider) {
    final isCurrentlyInactive = expense.isInactive;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                expense.description.isNotEmpty ? expense.description : expense.category,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: (isCurrentlyInactive ? Colors.green : Colors.orange).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isCurrentlyInactive ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                    color: isCurrentlyInactive ? Colors.green : Colors.orange,
                  ),
                ),
                title: Text(
                  isCurrentlyInactive ? 'Mark as Active' : 'Mark as Inactive',
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  isCurrentlyInactive
                      ? 'Include this transaction in totals'
                      : 'Exclude from totals (hidden from calculations)',
                  style: TextStyle(
                    color: isDark ? Colors.white54 : const Color(0xFF6B7280),
                    fontSize: 12,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  if (isCurrentlyInactive) {
                    await provider.markExpenseActive(expense.id);
                  } else {
                    await provider.markExpenseInactive(expense.id);
                  }
                },
              ),
              ListTile(
                leading: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.delete_rounded, color: Colors.red),
                ),
                title: Text(
                  'Delete Transaction',
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  'Permanently remove this transaction',
                  style: TextStyle(
                    color: isDark ? Colors.white54 : const Color(0xFF6B7280),
                    fontSize: 12,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _deleteExpenseWithUndo(context, expense);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTransactionList(BuildContext context, bool isDark) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        var expenses = _filterExpenses(provider.accountExpenses);
        
        if (expenses.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long_rounded,
                  size: 64,
                  color: isDark ? Colors.white24 : const Color(0xFFD1D5DB),
                ),
                const SizedBox(height: 16),
                Text(
                  _searchQuery.isNotEmpty 
                      ? 'No transactions found' 
                      : 'No transactions yet',
                  style: TextStyle(
                    color: isDark ? Colors.white54 : const Color(0xFF6B7280),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _searchQuery.isNotEmpty
                      ? 'Try a different search term'
                      : 'Add your first transaction or import from SMS',
                  style: TextStyle(
                    color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        
        final displayExpenses = _showAllTransactions 
            ? expenses 
            : expenses.take(10).toList();
        
        return Column(
          children: displayExpenses.asMap().entries.map((entry) {
            final index = entry.key;
            final expense = entry.value;
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildSlidableTransaction(context, expense, provider, index, isDark),
            );
          }).toList(),
        );
      },
    );
  }

  /// Dashboard widgets row: Streak card + mini quick-stat widgets
  Widget _buildDashboardWidgets(BuildContext context, bool isDark) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final expenses = provider.accountExpenses;
        
        // Calculate streak data from expenses
        final today = DateTime.now();
        final todayExpenses = expenses.where((e) {
          return e.date.year == today.year &&
                 e.date.month == today.month &&
                 e.date.day == today.day;
        }).toList();
        
        final todayTotal = todayExpenses
            .where((e) => e.isDebit)
            .fold(0.0, (sum, e) => sum + e.amount);
        
        // Count consecutive days with transactions (simple streak)
        int currentStreak = 0;
        for (int i = 0; i < 30; i++) {
          final day = today.subtract(Duration(days: i));
          final hasTransaction = expenses.any((e) =>
            e.date.year == day.year &&
            e.date.month == day.month &&
            e.date.day == day.day);
          if (hasTransaction) {
            currentStreak++;
          } else if (i > 0) {
            break;
          }
        }
        
        final longestStreak = currentStreak; // Simplified
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Streak card
            PremiumStreakCard(
              currentStreak: currentStreak,
              longestStreak: longestStreak,
              isActive: todayTotal > 0 || todayExpenses.isNotEmpty,
              totalSaved: null,
              daysUnderBudget: currentStreak,
              onTap: () {
                Navigator.push(
                  context,
                  PageTransitions.slideRight(page: const AnalyticsScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            // Mini stats row
            Row(
              children: [
                Expanded(
                  child: _buildMiniStatCard(
                    context,
                    isDark,
                    label: "Today's Spend",
                    value: _formatCurrency(todayTotal),
                    icon: Icons.today_rounded,
                    color: const Color(0xFFEF4444),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMiniStatCard(
                    context,
                    isDark,
                    label: 'Transactions',
                    value: '${expenses.length}',
                    icon: Icons.receipt_long_rounded,
                    color: const Color(0xFF667EEA),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildMiniStatCard(
    BuildContext context,
    bool isDark, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 14,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: isDark ? Colors.white54 : const Color(0xFF6B7280),
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Filter pills: All / Income / Expense
  Widget _buildFilterPills(BuildContext context, bool isDark) {
    const filters = ['All', 'Income', 'Expense'];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedFilterType == filter;
          
          Color chipColor;
          if (filter == 'Income') {
            chipColor = const Color(0xFF10B981);
          } else if (filter == 'Expense') {
            chipColor = const Color(0xFFEF4444);
          } else {
            chipColor = const Color(0xFF667EEA);
          }
          
          return GestureDetector(
            onTap: () => setState(() => _selectedFilterType = filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? chipColor.withOpacity(0.18)
                    : (isDark ? Colors.white.withOpacity(0.07) : Colors.white.withOpacity(0.8)),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? chipColor.withOpacity(0.6)
                      : (isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.08)),
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: chipColor.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (filter == 'Income') ...[
                    Icon(Icons.arrow_upward_rounded, size: 14, color: isSelected ? chipColor : Colors.green.withOpacity(0.6)),
                    const SizedBox(width: 4),
                  ] else if (filter == 'Expense') ...[
                    Icon(Icons.arrow_downward_rounded, size: 14, color: isSelected ? chipColor : Colors.red.withOpacity(0.6)),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    filter,
                    style: TextStyle(
                      color: isSelected
                          ? chipColor
                          : (isDark ? Colors.white70 : const Color(0xFF374151)),
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Import from SMS button
  Widget _buildImportButton(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          PageTransitions.slideRight(page: const SMSImportScreen()),
        );
        if (mounted) setState(() {});
      },
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        borderRadius: 14,
        glowColor: const Color(0xFF667EEA),
        glowIntensity: 0.3,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.sms_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Import from SMS',
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  Text(
                    'Scan your bank messages',
                    style: TextStyle(
                      color: isDark ? Colors.white54 : const Color(0xFF6B7280),
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
            ),
          ],
        ),
      ),
    );
  }

  /// Navigation drawer
  Widget _buildDrawer(BuildContext context, bool isDark) {
    return Drawer(
      backgroundColor: isDark ? const Color(0xFF1A1A2E) : Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.account_balance_wallet_rounded,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'ExpenseTracker AI',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your smart finance companion',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Navigation items
            _buildDrawerItem(
              context,
              icon: Icons.home_rounded,
              label: 'Home',
              isActive: true,
              isDark: isDark,
              onTap: () => Navigator.pop(context),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.analytics_rounded,
              label: 'Analytics',
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    PageTransitions.slideRight(page: const AnalyticsScreen()));
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.account_balance_wallet_rounded,
              label: 'Budget',
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    PageTransitions.slideRight(page: const BudgetScreen()));
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.calendar_month_rounded,
              label: 'Calendar',
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    PageTransitions.slideRight(page: const CalendarScreen()));
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.refresh_rounded,
              label: 'Recurring',
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    PageTransitions.slideRight(page: const RecurringScreen()));
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.auto_awesome_rounded,
              label: 'AI Insights',
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    PageTransitions.slideRight(page: const AIInsightsScreen()));
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.lightbulb_rounded,
              label: 'Insights',
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    PageTransitions.slideRight(page: const InsightsScreen()));
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.compare_arrows_rounded,
              label: 'Comparison',
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    PageTransitions.slideRight(page: const ComparisonScreen()));
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.emoji_events_rounded,
              label: 'Achievements',
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    PageTransitions.slideRight(page: const AchievementsScreen()));
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.sms_rounded,
              label: 'Import from SMS',
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    PageTransitions.slideRight(page: const SMSImportScreen()));
              },
            ),
            const Spacer(),
            Divider(color: isDark ? Colors.white12 : Colors.black12),
            _buildDrawerItem(
              context,
              icon: Icons.settings_rounded,
              label: 'Settings',
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    PageTransitions.slideRight(page: const SettingsScreen()));
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isDark,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF667EEA).withOpacity(0.15)
              : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: isActive ? const Color(0xFF667EEA) : (isDark ? Colors.white70 : const Color(0xFF374151)),
          size: 20,
        ),
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isActive
              ? const Color(0xFF667EEA)
              : (isDark ? Colors.white : const Color(0xFF1F2937)),
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          fontSize: 15,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}
