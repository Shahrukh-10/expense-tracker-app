import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'services/storage_service.dart';
import 'services/ai_service.dart';
import 'services/sms_service.dart';
import 'services/category_learning_service.dart';
import 'services/notification_service.dart';
import 'services/daily_limit_service.dart';
import 'services/streak_service.dart';
import 'services/undo_service.dart';
import 'services/quick_amounts_service.dart';
import 'services/duplicate_detection_service.dart';
import 'services/comparison_service.dart';
import 'models/expense_model.dart';
import 'screens/home_screen.dart';
import 'screens/add_expense_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/budget_screen.dart';
import 'screens/recurring_screen.dart';
import 'providers/expense_provider.dart';
import 'providers/theme_provider.dart';
import 'utils/page_transitions.dart';
import 'services/export_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize storage
    final storageService = StorageService();
    await storageService.initialize();
    
    // Initialize category learning service
    final categoryLearningService = CategoryLearningService();
    await categoryLearningService.initialize();
    
    // Initialize daily limit service
    final dailyLimitService = DailyLimitService();
    await dailyLimitService.initialize();
    
    // Initialize streak service
    final streakService = StreakService();
    await streakService.initialize();
    
    // Initialize quick amounts service
    final quickAmountsService = QuickAmountsService();
    await quickAmountsService.initialize();
    
    // Initialize undo service (no async init needed)
    final undoService = UndoService();
    
    // Initialize duplicate detection service (no async init needed)
    final duplicateDetectionService = DuplicateDetectionService();
    
    // Initialize comparison service (no async init needed)
    final comparisonService = ComparisonService();
    
    // Initialize notification service (wrapped in try-catch for safety)
    NotificationService? notificationService;
    try {
      notificationService = NotificationService();
      await notificationService.initialize();
      // Schedule daily notifications
      await notificationService.scheduleDailyReminder(hour: 20);
    } catch (notifError) {
      print('Notification init error (non-fatal): $notifError');
      // Continue without notifications - not critical
    }
    
    runApp(
      MultiProvider(
        providers: [
          Provider<StorageService>(create: (_) => storageService),
          Provider<AIService>(create: (_) => AIService()),
          Provider<SMSService>(create: (_) => SMSService()),
          Provider<ExportService>(create: (_) => ExportService()),
          Provider<CategoryLearningService>(create: (_) => categoryLearningService),
          Provider<DailyLimitService>(create: (_) => dailyLimitService),
          Provider<StreakService>(create: (_) => streakService),
          Provider<QuickAmountsService>(create: (_) => quickAmountsService),
          Provider<UndoService>(create: (_) => undoService),
          Provider<DuplicateDetectionService>(create: (_) => duplicateDetectionService),
          Provider<ComparisonService>(create: (_) => comparisonService),
          if (notificationService != null)
            Provider<NotificationService>(create: (_) => notificationService!),
          ChangeNotifierProvider<ThemeProvider>(
            create: (_) => ThemeProvider(),
          ),
          ChangeNotifierProvider<ExpenseProvider>(
            create: (context) => ExpenseProvider(
              context.read<StorageService>(),
              context.read<AIService>(),
              context.read<CategoryLearningService>(),
            ),
          ),
        ],
        child: const MyApp(),
      ),
    );
  } catch (e) {
    print('Init error: $e');
    runApp(const ErrorApp());
  }
}

class ErrorApp extends StatelessWidget {
  const ErrorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('Initialization Error: Check logs'),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          title: 'ExpenseTracker AI',
          debugShowCheckedModeBanner: false,
          theme: themeProvider.lightTheme,
          darkTheme: themeProvider.darkTheme,
          themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: const MainNavigationScreen(),
        );
      },
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late List<Widget> screens;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _fabAnimController;
  late Animation<double> _fabScaleAnimation;

  @override
  void initState() {
    super.initState();
    screens = [
      const HomeScreen(),
      const AnalyticsScreen(),
      const AddExpenseScreen(),
      const SettingsScreen(),
    ];
    
    _fabAnimController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _fabScaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _fabAnimController, curve: Curves.easeInOut),
    );
    
    // Request SMS permission on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestSmsPermission();
    });
  }
  
  @override
  void dispose() {
    _fabAnimController.dispose();
    super.dispose();
  }
  
  Future<void> _requestSmsPermission() async {
    try {
      final smsService = context.read<SMSService>();
      final hasPermission = await smsService.hasSmsPermission();
      print('Current SMS permission status: $hasPermission');
      
      if (!hasPermission) {
        print('Requesting SMS permission...');
        final granted = await smsService.requestSmsPermission();
        print('SMS permission request result: $granted');
      }
    } catch (e) {
      print('Error requesting SMS permission: $e');
    }
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    
    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(context, isDark, primaryColor),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            )
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_outlined, Icons.home, 'Home', primaryColor, isDark),
                _buildNavItem(1, Icons.analytics_outlined, Icons.analytics, 'Analytics', primaryColor, isDark),
                _buildAddButton(primaryColor),
                _buildMenuButton(primaryColor, isDark),
                _buildNavItem(3, Icons.settings_outlined, Icons.settings, 'Settings', primaryColor, isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildDrawer(BuildContext context, bool isDark, Color primaryColor) {
    return Drawer(
      backgroundColor: isDark ? const Color(0xFF1E1E30) : Colors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark 
                      ? [const Color(0xFF1A1A2E), const Color(0xFF16213E)]
                      : [const Color(0xFF667EEA), const Color(0xFF764BA2)],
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
                    'ExpenseTracker AI',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Smart money management',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Menu Items
            _buildDrawerItem(
              context,
              icon: Icons.savings_outlined,
              label: 'Budget',
              subtitle: 'Set spending limits',
              color: const Color(0xFF10B981),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  PageTransitions.slideRight(page: const BudgetScreen()),
                );
              },
              isDark: isDark,
            ).animate().fadeIn(delay: 100.ms, duration: 300.ms).slideX(begin: -0.1),
            
            _buildDrawerItem(
              context,
              icon: Icons.repeat_rounded,
              label: 'Recurring',
              subtitle: 'Manage subscriptions & bills',
              color: const Color(0xFF8B5CF6),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  PageTransitions.slideRight(page: const RecurringScreen()),
                );
              },
              isDark: isDark,
            ).animate().fadeIn(delay: 150.ms, duration: 300.ms).slideX(begin: -0.1),
            
            _buildDrawerItem(
              context,
              icon: Icons.file_download_outlined,
              label: 'Export Data',
              subtitle: 'CSV, PDF reports',
              color: const Color(0xFF3B82F6),
              onTap: () => _showExportOptions(context, isDark),
              isDark: isDark,
            ).animate().fadeIn(delay: 200.ms, duration: 300.ms).slideX(begin: -0.1),
            
            const Divider(height: 32),
            
            _buildDrawerItem(
              context,
              icon: Icons.analytics_outlined,
              label: 'Insights',
              subtitle: 'AI-powered analysis',
              color: const Color(0xFFEC4899),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 1);
              },
              isDark: isDark,
            ).animate().fadeIn(delay: 250.ms, duration: 300.ms).slideX(begin: -0.1),
            
            const Spacer(),
            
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
    BuildContext context, {
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: isDark ? Colors.white24 : const Color(0xFFD1D5DB),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _showExportOptions(BuildContext context, bool isDark) {
    Navigator.pop(context); // Close drawer
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E30) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Export Data',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose export format',
              style: TextStyle(
                color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildExportOption(
                    context,
                    icon: Icons.table_chart_outlined,
                    label: 'CSV',
                    color: const Color(0xFF10B981),
                    onTap: () => _exportData(context, 'csv'),
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildExportOption(
                    context,
                    icon: Icons.picture_as_pdf_outlined,
                    label: 'PDF',
                    color: const Color(0xFFEF4444),
                    onTap: () => _exportData(context, 'pdf'),
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
  
  Widget _buildExportOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _exportData(BuildContext context, String format) async {
    Navigator.pop(context); // Close bottom sheet
    
    final provider = context.read<ExpenseProvider>();
    final exportService = context.read<ExportService>();
    
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Text('Exporting to ${format.toUpperCase()}...'),
            ],
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      
      if (format == 'csv') {
        await exportService.exportToCSV(provider.allExpenses);
      } else {
        await exportService.exportToPDF(provider.allExpenses);
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Exported successfully!'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Export failed: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }
  
  Widget _buildNavItem(int index, IconData outlinedIcon, IconData filledIcon, String label, Color primaryColor, bool isDark) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected 
              ? primaryColor.withOpacity(0.15) 
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? filledIcon : outlinedIcon,
              color: isSelected 
                  ? primaryColor 
                  : (isDark ? const Color(0xFF64748B) : Colors.grey.shade400),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected 
                    ? primaryColor 
                    : (isDark ? const Color(0xFF64748B) : Colors.grey.shade400),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMenuButton(Color primaryColor, bool isDark) {
    return GestureDetector(
      onTap: _openDrawer,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.grid_view_rounded,
              color: isDark ? const Color(0xFF64748B) : Colors.grey.shade400,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              'More',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.normal,
                color: isDark ? const Color(0xFF64748B) : Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildAddButton(Color primaryColor) {
    return GestureDetector(
      onTapDown: (_) => _fabAnimController.forward(),
      onTapUp: (_) {
        _fabAnimController.reverse();
        setState(() => _currentIndex = 2);
      },
      onTapCancel: () => _fabAnimController.reverse(),
      child: AnimatedBuilder(
        animation: _fabScaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _fabScaleAnimation.value,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    primaryColor,
                    primaryColor.withOpacity(0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 26),
            ),
          );
        },
      ),
    );
  }
}
