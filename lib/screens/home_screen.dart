import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../models/expense_model.dart';
import '../widgets/animated_number.dart';
import '../widgets/daily_limit_progress.dart';
import '../widgets/glass/glass_card.dart';
import '../widgets/premium/premium_transaction_tile.dart';
import 'calendar_screen.dart';
import '../utils/page_transitions.dart';
import 'sms_import_screen.dart';
import 'transaction_detail_screen.dart';
import 'budget_screen.dart';
import 'recurring_screen.dart';
import 'ai_insights_screen.dart';
import 'add_expense_screen.dart';
import 'insights_screen.dart';
import 'achievements_screen.dart';
import 'comparison_screen.dart';
import 'analytics_screen.dart';
import 'settings_screen.dart';
import 'app_guide_screen.dart';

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
  String _searchQuery = '';
  String _selectedQuickFilter = 'Month';
  bool _isRefreshing = false;
  DateTime? _lastRefresh;
  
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
    if (_searchQuery.isEmpty) return expenses;
    
    final query = _searchQuery.toLowerCase();
    return expenses.where((e) {
      return e.description.toLowerCase().contains(query) ||
             e.category.toLowerCase().contains(query) ||
             e.bankName.toLowerCase().contains(query) ||
             _formatCurrency(e.amount).contains(query);
    }).toList();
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
      backgroundColor: backgroundColor,
      drawer: _buildNavigationDrawer(context, isDark),
      body: RefreshIndicator(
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
                    
                    // Quick Stats
                    _buildQuickStats(context, isDark),
                    const SizedBox(height: 20),
                    
                    // AI Insights Button
                    _buildAIInsightsButton(context, isDark),
                    const SizedBox(height: 24),
                    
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
      // FAB for adding expense
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            PageTransitions.slideUp(page: const AddExpenseScreen()),
          );
        },
        backgroundColor: const Color(0xFF667EEA),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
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
                  // Menu button
                  GestureDetector(
                    onTap: () => Scaffold.of(context).openDrawer(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.menu_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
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
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Your Finances',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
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

  Widget _buildNavigationDrawer(BuildContext context, bool isDark) {
    return Drawer(
      backgroundColor: isDark ? const Color(0xFF1A1A2E) : Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Expense Tracker',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'AI-Powered Finance',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            
            // Menu items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _buildDrawerItem(context, isDark,
                    icon: Icons.home_rounded,
                    label: 'Home',
                    isSelected: true,
                    onTap: () => Navigator.pop(context),
                  ),
                  _buildDrawerItem(context, isDark,
                    icon: Icons.insights_rounded,
                    label: 'Financial Insights',
                    color: const Color(0xFF8B5CF6),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const InsightsScreen()));
                    },
                  ),
                  _buildDrawerItem(context, isDark,
                    icon: Icons.emoji_events_rounded,
                    label: 'Achievements',
                    color: const Color(0xFFF59E0B),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const AchievementsScreen()));
                    },
                  ),
                  _buildDrawerItem(context, isDark,
                    icon: Icons.calendar_month_rounded,
                    label: 'Calendar View',
                    color: const Color(0xFFEC4899),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const CalendarScreen()));
                    },
                  ),
                  _buildDrawerItem(context, isDark,
                    icon: Icons.compare_arrows_rounded,
                    label: 'Period Comparison',
                    color: const Color(0xFF06B6D4),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const ComparisonScreen()));
                    },
                  ),
                  _buildDrawerItem(context, isDark,
                    icon: Icons.analytics_rounded,
                    label: 'Analytics',
                    color: const Color(0xFF10B981),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const AnalyticsScreen()));
                    },
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Divider(color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
                  ),
                  
                  _buildDrawerItem(context, isDark,
                    icon: Icons.savings_rounded,
                    label: 'Budget Goals',
                    color: const Color(0xFF22C55E),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const BudgetScreen()));
                    },
                  ),
                  _buildDrawerItem(context, isDark,
                    icon: Icons.repeat_rounded,
                    label: 'Recurring',
                    color: const Color(0xFF8B5CF6),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const RecurringScreen()));
                    },
                  ),
                  _buildDrawerItem(context, isDark,
                    icon: Icons.auto_awesome_rounded,
                    label: 'AI Insights',
                    color: const Color(0xFF667EEA),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideUp(page: const AIInsightsScreen()));
                    },
                  ),
                  _buildDrawerItem(context, isDark,
                    icon: Icons.help_outline_rounded,
                    label: 'App Guide',
                    color: const Color(0xFF06B6D4),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const AppGuideScreen()));
                    },
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Divider(color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
                  ),
                  
                  _buildDrawerItem(context, isDark,
                    icon: Icons.settings_rounded,
                    label: 'Settings',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const SettingsScreen()));
                    },
                  ),
                ],
              ),
            ),
            
            // Version info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Version 1.0.0',
                style: TextStyle(
                  color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String label,
    Color? color,
    bool isSelected = false,
    required VoidCallback onTap,
  }) {
    final itemColor = color ?? (isDark ? Colors.white70 : const Color(0xFF6B7280));
    
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (isSelected ? const Color(0xFF667EEA) : itemColor).withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: isSelected ? const Color(0xFF667EEA) : itemColor,
          size: 22,
        ),
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected 
              ? const Color(0xFF667EEA) 
              : (isDark ? Colors.white : const Color(0xFF1F2937)),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          fontSize: 15,
        ),
      ),
      selected: isSelected,
      selectedTileColor: const Color(0xFF667EEA).withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      onTap: onTap,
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
            onTap: () => Navigator.push(context, PageTransitions.slideRight(page: const CalendarScreen())),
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
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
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
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₹${_formatAmount(avgTransaction)}',
                          style: TextStyle(
                            color: isDark ? Colors.white : const Color(0xFF1F2937),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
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
                          ),
                          const SizedBox(height: 4),
                          Text(
                            topCategory,
                            style: TextStyle(
                              color: isDark ? Colors.white : const Color(0xFF1F2937),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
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
              Text(
                label,
                style: TextStyle(
                  color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _formatCurrency(amount),
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1F2937),
              fontSize: 18,
              fontWeight: FontWeight.bold,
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
    return Row(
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
              child: PremiumTransactionTile(
                title: expense.description,
                amount: expense.amount,
                isExpense: expense.isDebit,
                category: expense.category,
                categoryColor: _getCategoryColor(expense.category),
                dateTime: expense.date,
                paymentMethod: expense.bankName.isNotEmpty ? expense.bankName : null,
                animationIndex: index,
                onTap: () {
                  Navigator.push(
                    context,
                    PageTransitions.slideRight(
                      page: TransactionDetailScreen(expense: expense),
                    ),
                  );
                },
                onDelete: () async {
                  await provider.deleteExpense(expense.id);
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
