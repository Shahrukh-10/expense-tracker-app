import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/glass/glass_card.dart';
import '../widgets/animated/liquid_background.dart';

class AppGuideScreen extends StatelessWidget {
  const AppGuideScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F0F1E) : const Color(0xFFF8F9FC),
      body: LiquidBackground(
        orbCount: 3,
        opacity: isDark ? 0.12 : 0.06,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // App Bar
            SliverAppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              expandedHeight: 140,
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
                  'App Guide',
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
                      colors: isDark
                          ? [const Color(0xFF1A1A2E), const Color(0xFF0F0F1E)]
                          : [const Color(0xFF667EEA).withOpacity(0.1), const Color(0xFFF8F9FC)],
                    ),
                  ),
                ),
              ),
            ),
            
            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Intro
                    _buildIntroCard(isDark),
                    const SizedBox(height: 20),
                    
                    // Core Features
                    _buildSectionHeader('💰 Core Features', isDark),
                    const SizedBox(height: 12),
                    _buildFeatureSection(isDark, _coreFeatures),
                    const SizedBox(height: 24),
                    
                    // Analytics
                    _buildSectionHeader('📊 Analytics & Insights', isDark),
                    const SizedBox(height: 12),
                    _buildFeatureSection(isDark, _analyticsFeatures),
                    const SizedBox(height: 24),
                    
                    // Budgeting
                    _buildSectionHeader('🎯 Budgeting', isDark),
                    const SizedBox(height: 12),
                    _buildFeatureSection(isDark, _budgetingFeatures),
                    const SizedBox(height: 24),
                    
                    // Gamification
                    _buildSectionHeader('🔥 Gamification', isDark),
                    const SizedBox(height: 12),
                    _buildFeatureSection(isDark, _gamificationFeatures),
                    const SizedBox(height: 24),
                    
                    // Quick Actions
                    _buildSectionHeader('⚡ Quick Actions', isDark),
                    const SizedBox(height: 12),
                    _buildFeatureSection(isDark, _quickActionFeatures),
                    const SizedBox(height: 24),
                    
                    // Security
                    _buildSectionHeader('🔒 Security', isDark),
                    const SizedBox(height: 12),
                    _buildFeatureSection(isDark, _securityFeatures),
                    const SizedBox(height: 24),
                    
                    // Convenience
                    _buildSectionHeader('📱 Convenience', isDark),
                    const SizedBox(height: 12),
                    _buildFeatureSection(isDark, _convenienceFeatures),
                    const SizedBox(height: 24),
                    
                    // Pro Tips
                    _buildProTipsSection(isDark),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntroCard(bool isDark) {
    return GlassCard(
      glowColor: const Color(0xFF667EEA),
      glowIntensity: 0.3,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to Expense Tracker AI',
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your AI-powered personal finance companion with 30+ premium features',
                  style: TextStyle(
                    color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        color: isDark ? Colors.white : const Color(0xFF1F2937),
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildFeatureSection(bool isDark, List<_FeatureItem> features) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: features.asMap().entries.map((entry) {
          final index = entry.key;
          final feature = entry.value;
          final isLast = index == features.length - 1;
          
          return Column(
            children: [
              _buildFeatureRow(isDark, feature),
              if (!isLast)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Divider(
                    color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                    height: 1,
                  ),
                ),
            ],
          );
        }).toList(),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05);
  }

  Widget _buildFeatureRow(bool isDark, _FeatureItem feature) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: feature.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              feature.icon,
              color: feature.color,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  feature.description,
                  style: TextStyle(
                    color: isDark ? Colors.white54 : const Color(0xFF6B7280),
                    fontSize: 12,
                  ),
                ),
                if (feature.howTo != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: feature.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '💡 ${feature.howTo}',
                      style: TextStyle(
                        color: feature.color,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProTipsSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('💎 Pro Tips', isDark),
        const SizedBox(height: 12),
        GlassCard(
          glowColor: const Color(0xFFF59E0B),
          glowIntensity: 0.2,
          borderGradient: const LinearGradient(
            colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
          ),
          child: Column(
            children: [
              _buildProTip(
                isDark,
                '🎯',
                'Set a daily limit',
                'Go to Settings → Daily Spending Limit. Get alerts at 50%, 80%, and 100%.',
              ),
              const SizedBox(height: 12),
              _buildProTip(
                isDark,
                '🔄',
                'Pull to refresh',
                'Pull down on home screen to auto-detect new SMS transactions.',
              ),
              const SizedBox(height: 12),
              _buildProTip(
                isDark,
                '📊',
                'Compare periods',
                'Use Period Comparison to see how your spending changed month-over-month.',
              ),
              const SizedBox(height: 12),
              _buildProTip(
                isDark,
                '🏆',
                'Unlock achievements',
                'Complete challenges like "7-day streak" or "Save ₹5000" to earn badges.',
              ),
              const SizedBox(height: 12),
              _buildProTip(
                isDark,
                '⚡',
                'Quick entry',
                'Use math expressions in amount field: "500+200+150" calculates automatically.',
              ),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.05),
      ],
    );
  }

  Widget _buildProTip(bool isDark, String emoji, String title, String description) {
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
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(
                  color: isDark ? Colors.white54 : const Color(0xFF6B7280),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Feature Data
  static final List<_FeatureItem> _coreFeatures = [
    _FeatureItem(
      icon: Icons.add_circle_rounded,
      title: 'Add Expense',
      description: 'Manually add expenses with category, amount, and payment method',
      howTo: 'Tap the + button on home screen',
      color: const Color(0xFF667EEA),
    ),
    _FeatureItem(
      icon: Icons.sms_rounded,
      title: 'SMS Auto-Detection',
      description: 'Automatically imports transactions from bank SMS messages',
      howTo: 'Pull down to refresh or tap Import',
      color: const Color(0xFF3B82F6),
    ),
    _FeatureItem(
      icon: Icons.swipe_rounded,
      title: 'Swipe Actions',
      description: 'Swipe left to delete, swipe right to edit any transaction',
      howTo: 'Swipe on any transaction card',
      color: const Color(0xFF10B981),
    ),
    _FeatureItem(
      icon: Icons.undo_rounded,
      title: 'Undo Delete',
      description: 'Accidentally deleted? Tap UNDO within 5 seconds to restore',
      howTo: 'Look for UNDO button in snackbar',
      color: const Color(0xFFEF4444),
    ),
  ];

  static final List<_FeatureItem> _analyticsFeatures = [
    _FeatureItem(
      icon: Icons.insights_rounded,
      title: 'Financial Insights',
      description: 'AI-powered analysis of your spending patterns and habits',
      howTo: 'Menu → Financial Insights',
      color: const Color(0xFF8B5CF6),
    ),
    _FeatureItem(
      icon: Icons.pie_chart_rounded,
      title: 'Category Charts',
      description: 'Visual breakdown of spending by category with trends',
      howTo: 'Menu → Analytics',
      color: const Color(0xFFEC4899),
    ),
    _FeatureItem(
      icon: Icons.compare_arrows_rounded,
      title: 'Period Comparison',
      description: 'Compare spending between different time periods',
      howTo: 'Menu → Period Comparison',
      color: const Color(0xFF06B6D4),
    ),
    _FeatureItem(
      icon: Icons.calendar_month_rounded,
      title: 'Calendar Heatmap',
      description: 'See your spending intensity across the month',
      howTo: 'Menu → Calendar View',
      color: const Color(0xFFF59E0B),
    ),
  ];

  static final List<_FeatureItem> _budgetingFeatures = [
    _FeatureItem(
      icon: Icons.speed_rounded,
      title: 'Daily Spending Limit',
      description: 'Set a daily limit and track progress with visual gauge',
      howTo: 'Settings → Daily Spending Limit',
      color: const Color(0xFF10B981),
    ),
    _FeatureItem(
      icon: Icons.savings_rounded,
      title: 'Category Budgets',
      description: 'Set budgets for specific categories like Food, Transport',
      howTo: 'Menu → Budget Goals',
      color: const Color(0xFF22C55E),
    ),
    _FeatureItem(
      icon: Icons.notifications_active_rounded,
      title: 'Budget Alerts',
      description: 'Get notified at 50%, 80%, and 100% of your budget',
      howTo: 'Automatic when limits are set',
      color: const Color(0xFFEF4444),
    ),
  ];

  static final List<_FeatureItem> _gamificationFeatures = [
    _FeatureItem(
      icon: Icons.local_fire_department_rounded,
      title: 'Spending Streaks',
      description: 'Build streaks by staying under your daily limit',
      howTo: 'Visible on home screen when active',
      color: const Color(0xFFEF4444),
    ),
    _FeatureItem(
      icon: Icons.emoji_events_rounded,
      title: 'Achievements',
      description: '19+ achievements to unlock: First Entry, Saver, Streak Master',
      howTo: 'Menu → Achievements',
      color: const Color(0xFFF59E0B),
    ),
    _FeatureItem(
      icon: Icons.leaderboard_rounded,
      title: 'Monthly Score',
      description: 'Earn points for good financial habits each month',
      howTo: 'View in Achievements screen',
      color: const Color(0xFF8B5CF6),
    ),
  ];

  static final List<_FeatureItem> _quickActionFeatures = [
    _FeatureItem(
      icon: Icons.attach_money_rounded,
      title: 'Quick Amount Buttons',
      description: 'Tap preset amounts (₹50, ₹100, ₹500) for faster entry',
      howTo: 'Available in Add Expense screen',
      color: const Color(0xFF10B981),
    ),
    _FeatureItem(
      icon: Icons.calculate_rounded,
      title: 'Math Expressions',
      description: 'Enter "100+50+25" and it calculates automatically',
      howTo: 'Type expression in amount field',
      color: const Color(0xFF3B82F6),
    ),
    _FeatureItem(
      icon: Icons.widgets_rounded,
      title: 'Home Widgets',
      description: 'Add widgets to your home screen for quick access',
      howTo: 'Long-press home screen → Widgets',
      color: const Color(0xFF8B5CF6),
    ),
  ];

  static final List<_FeatureItem> _securityFeatures = [
    _FeatureItem(
      icon: Icons.fingerprint_rounded,
      title: 'Biometric Lock',
      description: 'Secure your app with fingerprint or Face ID',
      howTo: 'Settings → Security → Enable Biometric',
      color: const Color(0xFF667EEA),
    ),
    _FeatureItem(
      icon: Icons.pin_rounded,
      title: 'PIN Protection',
      description: 'Set a 4-digit PIN as fallback security',
      howTo: 'Settings → Security → Set PIN',
      color: const Color(0xFF8B5CF6),
    ),
    _FeatureItem(
      icon: Icons.visibility_off_rounded,
      title: 'Hide Amounts',
      description: 'Mask sensitive amounts when others might see your screen',
      howTo: 'Quick toggle in app bar',
      color: const Color(0xFF6B7280),
    ),
  ];

  static final List<_FeatureItem> _convenienceFeatures = [
    _FeatureItem(
      icon: Icons.search_rounded,
      title: 'Search & Filters',
      description: 'Search transactions by name, category, bank, or amount',
      howTo: 'Use search bar on home screen',
      color: const Color(0xFF6B7280),
    ),
    _FeatureItem(
      icon: Icons.file_download_rounded,
      title: 'Export Data',
      description: 'Export your transactions as CSV or PDF reports',
      howTo: 'Settings → Export Data',
      color: const Color(0xFF10B981),
    ),
    _FeatureItem(
      icon: Icons.backup_rounded,
      title: 'Backup & Restore',
      description: 'Backup your data to cloud and restore on new device',
      howTo: 'Settings → Backup & Restore',
      color: const Color(0xFF3B82F6),
    ),
    _FeatureItem(
      icon: Icons.dark_mode_rounded,
      title: 'Dark/Light Theme',
      description: 'Choose your preferred theme or follow system',
      howTo: 'Settings → Appearance',
      color: const Color(0xFF8B5CF6),
    ),
  ];
}

class _FeatureItem {
  final IconData icon;
  final String title;
  final String description;
  final String? howTo;
  final Color color;

  _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
    this.howTo,
    required this.color,
  });
}
