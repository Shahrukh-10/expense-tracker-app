import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../models/expense_model.dart';
import '../widgets/animated_number.dart';
import '../widgets/animated_card.dart';
import '../widgets/space_background.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/daily_limit_progress.dart';
// Glass widgets for liquid morphism
import '../widgets/glass/glass_card.dart';
import '../widgets/animated/liquid_background.dart';
import '../widgets/premium/premium_balance_card.dart';
import '../widgets/premium/premium_streak_card.dart';
import '../widgets/premium/daily_limit_widget.dart';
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
import '../services/undo_service.dart';
import '../services/streak_service.dart';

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
  String _selectedQuickFilter = 'Month'; // Week, Month, Year, All
  bool _isRefreshing = false;
  DateTime? _lastRefresh;
  String _sortBy = 'date'; // date, amount, category
  bool _sortAscending = false; // false = descending (newest/highest first)
  
  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    
    // Add lifecycle observer for auto-refresh on app resume
    WidgetsBinding.instance.addObserver(this);
    
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text);
    });
    
    // Initialize quick filter based on current date range
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncQuickFilterWithDateRange();
      // Auto-refresh on first load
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
    
    // Auto-refresh when app comes to foreground
    if (state == AppLifecycleState.resumed) {
      print('App resumed - checking for new transactions...');
      _autoRefreshSMS();
    }
  }
  
  /// Auto-refresh SMS transactions (with debounce to prevent too frequent calls)
  Future<void> _autoRefreshSMS() async {
    // Debounce: Don't refresh if we refreshed within last 10 seconds
    if (_lastRefresh != null && DateTime.now().difference(_lastRefresh!) < const Duration(seconds: 10)) {
      print('Skipping auto-refresh - too recent');
      return;
    }
    
    if (_isRefreshing) return;
    
    setState(() => _isRefreshing = true);
    _lastRefresh = DateTime.now();
    
    try {
      final provider = context.read<ExpenseProvider>();
      final result = await provider.autoDetectSMS();
      final added = result['added'] ?? 0;
      
      if (added > 0) {
        // Show snackbar for new transactions
        if (mounted) {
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
      }
    } catch (e) {
      print('Auto-refresh error: $e');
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

  // Format currency with full amount (no abbreviations)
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
      print('Refresh error: $e');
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
        await provider.setDateRange(
          now.subtract(const Duration(days: 7)),
          now,
        );
        break;
      case 'Month':
        await provider.setDateRange(
          DateTime(now.year, now.month, 1),
          now,
        );
        break;
      case 'Year':
        await provider.setDateRange(
          DateTime(now.year, 1, 1),
          now,
        );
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
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F0F1E) : const Color(0xFFF8F9FC),
      drawer: _buildNavigationDrawer(context, isDark),
      body: LiquidBackground(
        orbCount: 3,
        opacity: isDark ? 0.15 : 0.08,
        child: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: const Color(0xFF667EEA),
        backgroundColor: isDark ? const Color(0xFF1E1E30) : Colors.white,
        displacement: 60,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Premium Header with Space Animation
            SliverAppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              expandedHeight: 160,
              floating: false,
              pinned: false,
              flexibleSpace: FlexibleSpaceBar(
                background: SpaceBackground(
                  isDark: isDark,
                  child: Container(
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
                                          letterSpacing: 0.5,
                                        ),
                                      ).animate().fadeIn(duration: 500.ms),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Your Finances',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: -0.5,
                                        ),
                                      ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.1),
                                    ],
                                  ),
                                ),
                                // Sync indicator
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
                              DateFormat('EEEE, MMMM d, yyyy').format(_now),
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 13,
                              ),
                            ).animate().fadeIn(duration: 700.ms),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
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
                    
                    // Date Range Selector with Quick Filters
                    _buildDateRangeSelector(context, isDark),
                    const SizedBox(height: 16),
                    
                    // Account Pills
                    _buildAccountPills(context, isDark),
                    const SizedBox(height: 20),
                    
                    // Balance Card
                    _buildBalanceCard(context, isDark),
                    
                    // Daily Spending Limit Progress
                    const DailyLimitProgress(),
                    const SizedBox(height: 16),
                    
                    // Quick Stats Row
                    _buildQuickStats(context, isDark),
                    const SizedBox(height: 20),
                    
                    // Dashboard Widgets Row
                    _buildDashboardWidgets(context, isDark),
                    const SizedBox(height: 20),
                    
                    // AI Insights Button
                    _buildAIInsightsButton(context, isDark),
                    const SizedBox(height: 24),
                    
                    // Transaction Filter Pills
                    _buildFilterPills(context, isDark),
                    const SizedBox(height: 16),
                    
                    // Import Button
                    _buildImportButton(context, isDark),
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
      ), // Close LiquidBackground
    );
  }

  /// Navigation drawer with access to all features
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
              decoration: BoxDecoration(
                gradient: const LinearGradient(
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
                  _buildDrawerItem(
                    context, isDark,
                    icon: Icons.home_rounded,
                    label: 'Home',
                    isSelected: true,
                    onTap: () => Navigator.pop(context),
                  ),
                  _buildDrawerItem(
                    context, isDark,
                    icon: Icons.insights_rounded,
                    label: 'Financial Insights',
                    color: const Color(0xFF8B5CF6),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const InsightsScreen()));
                    },
                  ),
                  _buildDrawerItem(
                    context, isDark,
                    icon: Icons.emoji_events_rounded,
                    label: 'Achievements',
                    color: const Color(0xFFF59E0B),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const AchievementsScreen()));
                    },
                  ),
                  _buildDrawerItem(
                    context, isDark,
                    icon: Icons.calendar_month_rounded,
                    label: 'Calendar View',
                    color: const Color(0xFFEC4899),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const CalendarScreen()));
                    },
                  ),
                  _buildDrawerItem(
                    context, isDark,
                    icon: Icons.compare_arrows_rounded,
                    label: 'Period Comparison',
                    color: const Color(0xFF06B6D4),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const ComparisonScreen()));
                    },
                  ),
                  _buildDrawerItem(
                    context, isDark,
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
                  
                  _buildDrawerItem(
                    context, isDark,
                    icon: Icons.savings_rounded,
                    label: 'Budget Goals',
                    color: const Color(0xFF22C55E),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const BudgetScreen()));
                    },
                  ),
                  _buildDrawerItem(
                    context, isDark,
                    icon: Icons.repeat_rounded,
                    label: 'Recurring',
                    color: const Color(0xFF8B5CF6),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideRight(page: const RecurringScreen()));
                    },
                  ),
                  _buildDrawerItem(
                    context, isDark,
                    icon: Icons.auto_awesome_rounded,
                    label: 'AI Insights',
                    color: const Color(0xFF667EEA),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, PageTransitions.slideUp(page: const AIInsightsScreen()));
                    },
                  ),
                  _buildDrawerItem(
                    context, isDark,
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
                  
                  _buildDrawerItem(
                    context, isDark,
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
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
            color: _isSearchExpanded
                ? const Color(0xFF667EEA).withOpacity(0.2)
                : (isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.04)),
            blurRadius: _isSearchExpanded ? 12 : 8,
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
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1);
  }

  Widget _buildQuickActions(BuildContext context, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickActionButton(
            icon: Icons.savings_rounded,
            label: 'Budget',
            color: const Color(0xFF10B981),
            onTap: () => Navigator.push(
              context,
              PageTransitions.slideRight(page: const BudgetScreen()),
            ),
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildQuickActionButton(
            icon: Icons.calendar_month_rounded,
            label: 'Calendar',
            color: const Color(0xFFEC4899),
            onTap: () => Navigator.push(
              context,
              PageTransitions.slideRight(page: const CalendarScreen()),
            ),
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildQuickActionButton(
            icon: Icons.repeat_rounded,
            label: 'Recurring',
            color: const Color(0xFF8B5CF6),
            onTap: () => Navigator.push(
              context,
              PageTransitions.slideRight(page: const RecurringScreen()),
            ),
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildQuickActionButton(
            icon: Icons.sms_rounded,
            label: 'Import',
            color: const Color(0xFF3B82F6),
            onTap: () => Navigator.push(
              context,
              PageTransitions.slideUp(page: const SMSImportScreen()),
            ),
            isDark: isDark,
          ),
        ),
      ],
    ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.1);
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
                // Custom date picker button
                GestureDetector(
                  onTap: () => _showDateRangePicker(context, provider, isDark),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: hasFilter && _selectedQuickFilter != 'Week' && 
                             _selectedQuickFilter != 'Month' && _selectedQuickFilter != 'Year' && _selectedQuickFilter != 'All'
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
                      child: const Icon(
                        Icons.close,
                        color: Color(0xFF667EEA),
                        size: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ).animate().fadeIn(delay: 150.ms, duration: 400.ms);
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
              _buildPill(
                'All Accounts',
                selected == null,
                isDark,
                () => provider.selectAccount(null),
              ),
              ...accounts.asMap().entries.map((entry) {
                final index = entry.key;
                final acc = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: _buildPill(
                    acc.displayName,
                    selected == acc,
                    isDark,
                    () => provider.selectAccount(acc),
                    bankColor: _getBankColor(acc.bankName),
                  ).animate(delay: Duration(milliseconds: 50 * index))
                      .fadeIn(duration: 300.ms)
                      .slideX(begin: 0.1),
                );
              }),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms, duration: 400.ms);
      },
    );
  }

  Widget _buildPill(String label, bool isSelected, bool isDark, VoidCallback onTap, {Color? bankColor}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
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
          ] : [
            BoxShadow(
              color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (bankColor != null && !isSelected) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: bankColor,
                  shape: BoxShape.circle,
                ),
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

  Widget _buildBalanceCard(BuildContext context, bool isDark) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final summary = provider.getAccountSummary(provider.selectedAccount);
        final netChange = summary['netChange'] as double? ?? 0;
        final totalCredits = summary['totalCredits'] as double? ?? 0;
        final totalDebits = summary['totalDebits'] as double? ?? 0;
        final totalCount = summary['totalCount'] as int? ?? 0;
        final isPositive = netChange >= 0;
        
        // Calculate average transaction
        final avgTransaction = totalCount > 0 ? (totalCredits + totalDebits) / totalCount : 0.0;
        
        // Get top spending category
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
        
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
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
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark 
                    ? Colors.black.withOpacity(0.3) 
                    : Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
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
              
              // Main amount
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
              
              // Divider
              Container(
                height: 1,
                color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
              ),
              
              const SizedBox(height: 16),
              
              // Info row
              Row(
                children: [
                  // Average transaction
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
                  
                  // Divider
                  Container(
                    width: 1,
                    height: 40,
                    color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                  ),
                  
                  // Top category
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
        ).animate().fadeIn(delay: 250.ms, duration: 500.ms).slideY(begin: 0.1);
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
        final creditCount = summary['creditCount'] as int? ?? 0;
        final debitCount = summary['debitCount'] as int? ?? 0;
        
        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Money In',
                credits,
                '$creditCount credits',
                const Color(0xFF10B981),
                Icons.arrow_downward_rounded,
                isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Money Out',
                debits,
                '$debitCount debits',
                const Color(0xFFEF4444),
                Icons.arrow_upward_rounded,
                isDark,
              ),
            ),
          ],
        ).animate().fadeIn(delay: 300.ms, duration: 500.ms).slideY(begin: 0.1);
      },
    );
  }

  Widget _buildStatCard(String title, double amount, String subtitle, Color color, IconData icon, bool isDark) {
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
              Text(
                title,
                style: TextStyle(
                  color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedNumber(
            value: amount,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1F2937),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            duration: const Duration(milliseconds: 1500),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardWidgets(BuildContext context, bool isDark) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final expenses = provider.allExpenses;
        
        return Row(
          children: [
            Expanded(
              child: SpendingTrendMiniWidget(
                expenses: expenses,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TopCategoriesWidget(
                expenses: expenses,
                isDark: isDark,
              ),
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildAIInsightsButton(BuildContext context, bool isDark) {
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
            const SizedBox(width: 14),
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
                    'Get smart spending analysis',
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
                size: 18,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 350.ms, duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildFilterPills(BuildContext context, bool isDark) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final filter = provider.transactionFilter;
        
        return Row(
          children: [
            _buildFilterChip('All', filter == TransactionFilter.all, isDark, 
                () => provider.setTransactionFilter(TransactionFilter.all)),
            const SizedBox(width: 8),
            _buildFilterChip('Credits', filter == TransactionFilter.credits, isDark,
                () => provider.setTransactionFilter(TransactionFilter.credits),
                color: const Color(0xFF10B981)),
            const SizedBox(width: 8),
            _buildFilterChip('Debits', filter == TransactionFilter.debits, isDark,
                () => provider.setTransactionFilter(TransactionFilter.debits),
                color: const Color(0xFFEF4444)),
          ],
        ).animate().fadeIn(delay: 350.ms, duration: 400.ms);
      },
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, bool isDark, VoidCallback onTap, {Color? color}) {
    final chipColor = color ?? (isDark ? Colors.white : const Color(0xFF374151));
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected 
              ? chipColor.withOpacity(0.15) 
              : (isDark ? const Color(0xFF1E1E30) : Colors.white),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? chipColor : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? chipColor : (isDark ? Colors.white60 : const Color(0xFF6B7280)),
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildImportButton(BuildContext context, bool isDark) {
    return AnimatedButton(
      onPressed: () => Navigator.push(
        context,
        PageTransitions.slideUp(page: const SMSImportScreen()),
      ),
      gradient: const LinearGradient(
        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.sms_outlined, color: Colors.white, size: 18),
          SizedBox(width: 8),
          Text(
            'Import from SMS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms, duration: 400.ms).scale(begin: const Offset(0.98, 0.98));
  }

  Widget _buildTransactionsHeader(BuildContext context, bool isDark) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final expenses = _filterExpenses(provider.accountExpenses);
        final count = expenses.length;
        
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _searchQuery.isNotEmpty ? 'Search Results' : 'Transactions',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ).animate().fadeIn(delay: 450.ms, duration: 400.ms);
      },
    );
  }

  Widget _buildTransactionList(BuildContext context, bool isDark) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final expenses = _filterExpenses(provider.accountExpenses);
        
        if (expenses.isEmpty) {
          return _buildEmptyState(isDark, _searchQuery.isNotEmpty);
        }
        
        final displayExpenses = _showAllTransactions ? expenses : expenses.take(10).toList();
        
        return Column(
          children: [
            AnimationLimiter(
              child: Column(
                children: displayExpenses.asMap().entries.map((entry) {
                  final index = entry.key;
                  final expense = entry.value;
                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 375),
                    child: SlideAnimation(
                      horizontalOffset: 50.0,
                      child: FadeInAnimation(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _buildSlidableTransaction(expense, isDark, context),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            if (expenses.length > 10)
              GestureDetector(
                onTap: () => setState(() => _showAllTransactions = !_showAllTransactions),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E30) : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                    ),
                  ),
                  child: Text(
                    _showAllTransactions ? 'Show Less' : 'Show All ${expenses.length} Transactions',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF667EEA),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: Duration(milliseconds: 500 + 50 * displayExpenses.length), duration: 300.ms),
          ],
        );
      },
    );
  }

  /// Wraps transaction card with swipe actions (edit/delete)
  Widget _buildSlidableTransaction(Expense expense, bool isDark, BuildContext context) {
    return Slidable(
      key: ValueKey(expense.id),
      
      // Swipe right for edit
      startActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (_) {
              HapticFeedback.mediumImpact();
              _editExpense(context, expense);
            },
            backgroundColor: const Color(0xFF3B82F6),
            foregroundColor: Colors.white,
            icon: Icons.edit_rounded,
            label: 'Edit',
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
          ),
        ],
      ),
      
      // Swipe left for delete
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        dismissible: DismissiblePane(
          onDismissed: () {
            HapticFeedback.heavyImpact();
            _deleteExpenseWithUndo(context, expense);
          },
        ),
        children: [
          SlidableAction(
            onPressed: (_) {
              HapticFeedback.heavyImpact();
              _deleteExpenseWithUndo(context, expense);
            },
            backgroundColor: const Color(0xFFEF4444),
            foregroundColor: Colors.white,
            icon: Icons.delete_rounded,
            label: 'Delete',
            borderRadius: const BorderRadius.horizontal(right: Radius.circular(16)),
          ),
        ],
      ),
      
      child: _buildTransactionCard(expense, isDark, context),
    );
  }

  /// Edit expense - navigate to transaction detail screen
  void _editExpense(BuildContext context, Expense expense) {
    Navigator.push(
      context,
      PageTransitions.slideRight(
        page: TransactionDetailScreen(expense: expense),
      ),
    );
  }

  /// Delete expense with undo snackbar
  void _deleteExpenseWithUndo(BuildContext context, Expense expense) async {
    final provider = context.read<ExpenseProvider>();
    
    try {
      // Store for potential undo
      final undoService = context.read<UndoService>();
      undoService.storeDeletedExpense(expense);
      
      // Delete the expense
      await provider.deleteExpense(expense.id);
      
      // Show undo snackbar
      if (context.mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.delete_outline, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Deleted: ${expense.description}',
                    style: const TextStyle(color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF374151),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'UNDO',
              textColor: const Color(0xFF60A5FA),
              onPressed: () async {
                final restoredExpense = undoService.restoreExpense();
                if (restoredExpense != null) {
                  await provider.addExpense(restoredExpense);
                  HapticFeedback.mediumImpact();
                }
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting: $e'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    }
  }

  Widget _buildTransactionCard(Expense expense, bool isDark, BuildContext context) {
    final isCredit = expense.isCredit;
    final isInactive = expense.isInactive;
    final accentColor = isInactive 
        ? Colors.grey 
        : (isCredit ? const Color(0xFF10B981) : const Color(0xFFEF4444));
    final categoryIcon = _getCategoryIcon(expense.category);
    final timeStr = DateFormat('h:mm a').format(expense.date);
    final dateStr = DateFormat('MMM d, yyyy').format(expense.date);
    
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        PageTransitions.fadeScale(page: TransactionDetailScreen(expense: expense)),
      ),
      onLongPress: () => _showTransactionOptions(context, expense, isDark),
      child: Opacity(
        opacity: isInactive ? 0.5 : 1.0,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isInactive 
                ? (isDark ? const Color(0xFF15151F) : const Color(0xFFF5F5F5))
                : (isDark ? const Color(0xFF1E1E30) : Colors.white),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isInactive
                  ? (isDark ? const Color(0xFF252535) : const Color(0xFFD1D5DB))
                  : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
              style: isInactive ? BorderStyle.solid : BorderStyle.solid,
            ),
            boxShadow: isInactive ? [] : [
              BoxShadow(
                color: isDark ? Colors.black.withOpacity(0.15) : Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Inactive Banner
              if (isInactive) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.visibility_off, size: 14, color: Colors.orange),
                      const SizedBox(width: 6),
                      Text(
                        expense.inactiveReason ?? 'Excluded from totals',
                        style: const TextStyle(
                          color: Colors.orange,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              // Main Row
              Row(
                children: [
                  // Category Icon with colored background
                  Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        accentColor.withOpacity(0.15),
                        accentColor.withOpacity(0.08),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    categoryIcon,
                    color: accentColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                
                // Details Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Description
                      Text(
                        expense.description,
                        style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF1F2937),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Category + Payment Method
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              expense.category,
                              style: TextStyle(
                                color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            expense.paymentMethod,
                            style: TextStyle(
                              color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Amount Column
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Amount with sign
                    Text(
                      '${isCredit ? '+' : '-'}${_formatCurrency(expense.amount)}',
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Credit/Debit label
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isCredit ? 'CREDIT' : 'DEBIT',
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            // Bottom info row
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF16162A) : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  // Bank with colored dot
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _getBankColor(expense.bankName),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${expense.bankName} •• ${expense.accountNumber.replaceAll('XX', '')}',
                    style: TextStyle(
                      color: isDark ? Colors.white54 : const Color(0xFF6B7280),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  // Date and time
                  Icon(
                    Icons.access_time_rounded,
                    size: 12,
                    color: isDark ? Colors.white30 : const Color(0xFF9CA3AF),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$dateStr • $timeStr',
                    style: TextStyle(
                      color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
  
  /// Show transaction options (mark inactive, change category)
  void _showTransactionOptions(BuildContext context, Expense expense, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E30) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (expense.isCredit ? const Color(0xFF10B981) : const Color(0xFFEF4444)).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getCategoryIcon(expense.category),
                    color: expense.isCredit ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expense.description,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${_formatCurrency(expense.amount)} • ${expense.category}',
                        style: TextStyle(
                          color: isDark ? Colors.white54 : Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            
            // Mark Inactive / Active
            ListTile(
              leading: Icon(
                expense.isInactive ? Icons.visibility : Icons.visibility_off,
                color: expense.isInactive ? const Color(0xFF10B981) : Colors.orange,
              ),
              title: Text(
                expense.isInactive ? 'Mark as Active' : 'Mark as Inactive',
                style: TextStyle(color: isDark ? Colors.white : Colors.black),
              ),
              subtitle: Text(
                expense.isInactive ? 'Include in totals again' : 'Exclude from totals',
                style: TextStyle(color: isDark ? Colors.white54 : Colors.grey, fontSize: 12),
              ),
              onTap: () {
                Navigator.pop(ctx);
                if (expense.isInactive) {
                  context.read<ExpenseProvider>().markExpenseActive(expense.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Transaction marked as active'),
                      backgroundColor: Color(0xFF10B981),
                    ),
                  );
                } else {
                  _showInactiveReasonDialog(context, expense, isDark);
                }
              },
            ),
            
            // Change Category
            ListTile(
              leading: Icon(Icons.category, color: isDark ? Colors.white70 : Colors.grey[700]),
              title: Text(
                'Change Category',
                style: TextStyle(color: isDark ? Colors.white : Colors.black),
              ),
              subtitle: Text(
                'Current: ${expense.category}',
                style: TextStyle(color: isDark ? Colors.white54 : Colors.grey, fontSize: 12),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _showCategoryPicker(context, expense, isDark);
              },
            ),
            
            // Delete
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Delete Transaction', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(ctx);
                _confirmDelete(context, expense);
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
  
  /// Show dialog to enter reason for marking inactive
  void _showInactiveReasonDialog(BuildContext context, Expense expense, bool isDark) {
    final reasonController = TextEditingController();
    final reasons = [
      'Duplicate transaction',
      'Refund pending',
      'Transfer between own accounts',
      'Test transaction',
      'Cancelled order',
      'Other',
    ];
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E30) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Mark as Inactive',
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select or enter a reason (optional):',
              style: TextStyle(color: isDark ? Colors.white70 : Colors.grey[700], fontSize: 13),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: reasons.map((r) => GestureDetector(
                onTap: () => reasonController.text = r,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    r,
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.grey[700],
                      fontSize: 12,
                    ),
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                hintText: 'Custom reason...',
                hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey),
                filled: true,
                fillColor: isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: isDark ? Colors.white54 : Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              final reason = reasonController.text.trim().isEmpty ? null : reasonController.text.trim();
              context.read<ExpenseProvider>().markExpenseInactive(expense.id, reason: reason);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Transaction marked as inactive'),
                  backgroundColor: Colors.orange,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Mark Inactive', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  
  /// Show category picker
  void _showCategoryPicker(BuildContext context, Expense expense, bool isDark) {
    final categories = [
      {'name': 'Food', 'icon': Icons.restaurant_rounded, 'color': Colors.orange},
      {'name': 'Transport', 'icon': Icons.directions_car_rounded, 'color': Colors.blue},
      {'name': 'Shopping', 'icon': Icons.shopping_bag_rounded, 'color': Colors.pink},
      {'name': 'Entertainment', 'icon': Icons.movie_rounded, 'color': Colors.purple},
      {'name': 'Bills', 'icon': Icons.receipt_rounded, 'color': Colors.teal},
      {'name': 'Medical', 'icon': Icons.medical_services_rounded, 'color': Colors.red},
      {'name': 'Education', 'icon': Icons.school_rounded, 'color': Colors.indigo},
      {'name': 'Transfer', 'icon': Icons.swap_horiz_rounded, 'color': Colors.cyan},
      {'name': 'Investment', 'icon': Icons.trending_up_rounded, 'color': Colors.green},
      {'name': 'Groceries', 'icon': Icons.local_grocery_store_rounded, 'color': Colors.lime},
      {'name': 'Travel', 'icon': Icons.flight_rounded, 'color': Colors.deepOrange},
      {'name': 'Other', 'icon': Icons.more_horiz_rounded, 'color': Colors.grey},
    ];
    
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E30) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Category',
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: categories.map((cat) {
                final isSelected = expense.category == cat['name'];
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    if (!isSelected) {
                      context.read<ExpenseProvider>().updateExpenseCategory(expense.id, cat['name'] as String);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Category changed to ${cat['name']}'),
                          backgroundColor: const Color(0xFF10B981),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? (cat['color'] as Color).withOpacity(0.2)
                          : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6)),
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected ? Border.all(color: cat['color'] as Color, width: 2) : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(cat['icon'] as IconData, color: cat['color'] as Color, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          cat['name'] as String,
                          style: TextStyle(
                            color: isSelected ? cat['color'] as Color : (isDark ? Colors.white : Colors.black),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
  
  /// Confirm delete
  void _confirmDelete(BuildContext context, Expense expense) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction?'),
        content: Text('Are you sure you want to delete "${expense.description}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<ExpenseProvider>().deleteExpense(expense.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Transaction deleted'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  
  /// Get sort label for button
  String _getSortLabel() {
    switch (_sortBy) {
      case 'date': return 'Date';
      case 'amount': return 'Amount';
      case 'category': return 'Category';
      default: return 'Date';
    }
  }
  
  /// Show sort options
  void _showSortOptions(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E30) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sort Transactions',
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Sort by options
            _buildSortOption(ctx, isDark, 'date', 'Date', Icons.calendar_today),
            _buildSortOption(ctx, isDark, 'amount', 'Amount', Icons.attach_money),
            _buildSortOption(ctx, isDark, 'category', 'Category', Icons.category),
            
            const Divider(height: 24),
            
            // Sort order
            Row(
              children: [
                Text(
                  'Order: ',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 12),
                ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_downward, size: 16, color: !_sortAscending ? Colors.white : (isDark ? Colors.white70 : Colors.grey[700])),
                      const SizedBox(width: 4),
                      Text(_sortBy == 'date' ? 'Newest' : 'Highest'),
                    ],
                  ),
                  selected: !_sortAscending,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _sortAscending = false);
                      Navigator.pop(ctx);
                    }
                  },
                  selectedColor: const Color(0xFF6366F1),
                  labelStyle: TextStyle(color: !_sortAscending ? Colors.white : (isDark ? Colors.white70 : Colors.grey[700])),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_upward, size: 16, color: _sortAscending ? Colors.white : (isDark ? Colors.white70 : Colors.grey[700])),
                      const SizedBox(width: 4),
                      Text(_sortBy == 'date' ? 'Oldest' : 'Lowest'),
                    ],
                  ),
                  selected: _sortAscending,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _sortAscending = true);
                      Navigator.pop(ctx);
                    }
                  },
                  selectedColor: const Color(0xFF6366F1),
                  labelStyle: TextStyle(color: _sortAscending ? Colors.white : (isDark ? Colors.white70 : Colors.grey[700])),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSortOption(BuildContext ctx, bool isDark, String value, String label, IconData icon) {
    final isSelected = _sortBy == value;
    return ListTile(
      leading: Icon(icon, color: isSelected ? const Color(0xFF6366F1) : (isDark ? Colors.white70 : Colors.grey[700])),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? const Color(0xFF6366F1) : (isDark ? Colors.white : Colors.black),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected ? const Icon(Icons.check, color: Color(0xFF6366F1)) : null,
      onTap: () {
        setState(() => _sortBy = value);
        Navigator.pop(ctx);
      },
    );
  }
  
  /// Sort expenses based on current sort settings
  List<Expense> _sortExpenses(List<Expense> expenses) {
    final sorted = List<Expense>.from(expenses);
    
    switch (_sortBy) {
      case 'date':
        sorted.sort((a, b) => _sortAscending 
            ? a.date.compareTo(b.date) 
            : b.date.compareTo(a.date));
        break;
      case 'amount':
        sorted.sort((a, b) => _sortAscending 
            ? a.amount.compareTo(b.amount) 
            : b.amount.compareTo(a.amount));
        break;
      case 'category':
        sorted.sort((a, b) => _sortAscending 
            ? a.category.compareTo(b.category) 
            : b.category.compareTo(a.category));
        break;
    }
    
    return sorted;
  }
  
  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
      case 'food & dining':
        return Icons.restaurant_rounded;
      case 'transport':
      case 'transportation':
        return Icons.directions_car_rounded;
      case 'shopping':
        return Icons.shopping_bag_rounded;
      case 'entertainment':
        return Icons.movie_rounded;
      case 'bills':
      case 'utilities':
        return Icons.receipt_rounded;
      case 'medical':
      case 'healthcare':
        return Icons.medical_services_rounded;
      case 'salary':
      case 'income':
        return Icons.account_balance_wallet_rounded;
      case 'transfer':
        return Icons.swap_horiz_rounded;
      case 'investment':
        return Icons.trending_up_rounded;
      case 'groceries':
        return Icons.local_grocery_store_rounded;
      case 'education':
        return Icons.school_rounded;
      case 'travel':
        return Icons.flight_rounded;
      default:
        return Icons.payments_rounded;
    }
  }

  Widget _buildEmptyState(bool isDark, bool isSearchResult) {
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
              isSearchResult ? Icons.search_off_rounded : Icons.receipt_long_outlined,
              color: isDark ? Colors.white24 : const Color(0xFFD1D5DB),
              size: 36,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isSearchResult ? 'No matching transactions' : 'No transactions yet',
            style: TextStyle(
              color: isDark ? Colors.white60 : const Color(0xFF6B7280),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isSearchResult ? 'Try adjusting your search' : 'Import from SMS to get started',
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
