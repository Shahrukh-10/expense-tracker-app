import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/expense_provider.dart';
import '../services/daily_limit_service.dart';
import '../models/daily_limit.dart';
import '../widgets/glass/glass_card.dart';
import '../widgets/animated/liquid_background.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _enableNotifications = true;
  bool _enableSMSParsing = true;
  bool _enableDailyReport = true;
  String _reportTime = '20:00';
  
  // Daily limit state
  bool _dailyLimitEnabled = false;
  double _dailyLimitAmount = 1000;
  final TextEditingController _limitController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    _loadDailyLimitSettings();
  }
  
  void _loadDailyLimitSettings() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final dailyLimitService = context.read<DailyLimitService>();
        final limit = dailyLimitService.getDailyLimit();
        if (limit != null) {
          setState(() {
            _dailyLimitEnabled = limit.isEnabled;
            _dailyLimitAmount = limit.limit;
            _limitController.text = limit.limit.toStringAsFixed(0);
          });
        }
      } catch (e) {
        // Service not available
        print('DailyLimitService not available: $e');
      }
    });
  }
  
  Future<void> _updateDailyLimit(double amount) async {
    try {
      final dailyLimitService = context.read<DailyLimitService>();
      await dailyLimitService.updateLimitAmount(amount);
      setState(() => _dailyLimitAmount = amount);
    } catch (e) {
      print('Error updating daily limit: $e');
    }
  }
  
  Future<void> _toggleDailyLimit(bool enabled) async {
    try {
      final dailyLimitService = context.read<DailyLimitService>();
      if (enabled && dailyLimitService.getDailyLimit() == null) {
        // Create a new limit if none exists
        await dailyLimitService.setDailyLimit(DailyLimit(
          limit: _dailyLimitAmount,
          isEnabled: true,
          lastUpdated: DateTime.now(),
        ));
      } else {
        await dailyLimitService.toggleDailyLimit(enabled);
      }
      setState(() => _dailyLimitEnabled = enabled);
    } catch (e) {
      print('Error toggling daily limit: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            expandedHeight: 120,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark 
                        ? [const Color(0xFF4F46E5), const Color(0xFF7C3AED)]
                        : [primaryColor, primaryColor.withOpacity(0.8)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Text(
                          'Settings',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3),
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
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Appearance section
                  _buildSectionHeader('Appearance', Icons.palette, isDark, primaryColor),
                  _buildDarkModeToggle(context, isDark, primaryColor),
                  const SizedBox(height: 24),
                  
                  // Daily Spending Limit section
                  _buildSectionHeader('Daily Spending Limit', Icons.account_balance_wallet, isDark, const Color(0xFF10B981)),
                  _buildDailyLimitToggle(context, isDark, const Color(0xFF10B981)),
                  if (_dailyLimitEnabled)
                    _buildDailyLimitAmountInput(isDark, const Color(0xFF10B981)),
                  const SizedBox(height: 24),

                  // Notifications section
                  _buildSectionHeader('Notifications', Icons.notifications_outlined, isDark, primaryColor),
                  _buildToggleTile(
                    'Enable Notifications',
                    'Get alerts for large transactions',
                    Icons.notifications_active,
                    _enableNotifications,
                    (value) => setState(() => _enableNotifications = value),
                    isDark,
                    primaryColor,
                  ),
                  _buildToggleTile(
                    'Daily Report',
                    'Receive daily spending summary',
                    Icons.summarize,
                    _enableDailyReport,
                    (value) => setState(() => _enableDailyReport = value),
                    isDark,
                    primaryColor,
                  ),
                  if (_enableDailyReport)
                    _buildTimePicker('Report Time', _reportTime, isDark, primaryColor),
                  const SizedBox(height: 24),

                  // Data collection section
                  _buildSectionHeader('Data & Privacy', Icons.security, isDark, primaryColor),
                  _buildToggleTile(
                    'SMS Auto-Detection',
                    'Automatically parse SMS for transactions',
                    Icons.sms,
                    _enableSMSParsing,
                    (value) => setState(() => _enableSMSParsing = value),
                    isDark,
                    primaryColor,
                  ),
                  _buildSettingsTile(
                    'Data Storage',
                    'All data is stored locally on your device',
                    Icons.storage,
                    isDark,
                    primaryColor,
                  ),
                  _buildSettingsTile(
                    'Privacy Policy',
                    'View our privacy commitment',
                    Icons.privacy_tip,
                    isDark,
                    primaryColor,
                    onTap: () => _showPrivacyDialog(context, isDark),
                  ),
                  const SizedBox(height: 24),

                  // About section
                  _buildSectionHeader('About', Icons.info_outline, isDark, primaryColor),
                  _buildSettingsTile(
                    'Version',
                    '2.0.0 (Dark Mode Edition)',
                    Icons.info,
                    isDark,
                    primaryColor,
                  ),
                  _buildSettingsTile(
                    'Feedback',
                    'Help us improve',
                    Icons.feedback,
                    isDark,
                    primaryColor,
                    onTap: () {},
                  ),
                  _buildSettingsTile(
                    'Contact Support',
                    'Need help?',
                    Icons.help_center,
                    isDark,
                    primaryColor,
                    onTap: () {},
                  ),
                  const SizedBox(height: 24),

                  // Export section
                  _buildSectionHeader('Data', Icons.storage, isDark, const Color(0xFF3B82F6)),
                  _buildExportButton(isDark),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyLimitToggle(BuildContext context, bool isDark, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark 
              ? [const Color(0xFF1E293B), const Color(0xFF334155)]
              : [Colors.white, const Color(0xFFFAFAFA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _dailyLimitEnabled 
              ? color.withOpacity(0.5)
              : (isDark ? const Color(0xFF475569) : const Color(0xFFE2E8F0)),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark 
                ? Colors.black.withOpacity(0.3) 
                : color.withOpacity(_dailyLimitEnabled ? 0.1 : 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: _dailyLimitEnabled
                  ? LinearGradient(colors: [color, color.withOpacity(0.7)])
                  : null,
              color: _dailyLimitEnabled ? null : (isDark ? const Color(0xFF374151) : Colors.grey.shade200),
              borderRadius: BorderRadius.circular(12),
              boxShadow: _dailyLimitEnabled ? [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ] : null,
            ),
            child: Icon(
              Icons.savings_rounded,
              color: _dailyLimitEnabled ? Colors.white : Colors.grey,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enable Daily Limit',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _dailyLimitEnabled 
                      ? 'Track spending against daily budget'
                      : 'Set a daily spending cap',
                  style: TextStyle(
                    color: isDark ? const Color(0xFF94A3B8) : Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 1.1,
            child: Switch(
              value: _dailyLimitEnabled,
              onChanged: _toggleDailyLimit,
              activeColor: color,
              activeTrackColor: color.withOpacity(0.4),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.95, 0.95));
  }
  
  Widget _buildDailyLimitAmountInput(bool isDark, Color color) {
    // Preset amounts for quick selection
    final presetAmounts = [500.0, 1000.0, 2000.0, 5000.0];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12, left: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Limit Amount',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 12),
          
          // Amount input field
          TextField(
            controller: _limitController,
            keyboardType: TextInputType.number,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
            decoration: InputDecoration(
              prefixText: '₹ ',
              prefixStyle: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              hintText: '1000',
              hintStyle: TextStyle(
                color: isDark ? const Color(0xFF475569) : Colors.grey.shade400,
              ),
              filled: true,
              fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: color.withOpacity(0.3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: color, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            onChanged: (value) {
              final amount = double.tryParse(value);
              if (amount != null && amount > 0) {
                _updateDailyLimit(amount);
              }
            },
          ),
          
          const SizedBox(height: 12),
          
          // Preset amount buttons
          Text(
            'Quick Select',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? const Color(0xFF64748B) : Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presetAmounts.map((amount) {
              final isSelected = _dailyLimitAmount == amount;
              return GestureDetector(
                onTap: () {
                  _limitController.text = amount.toStringAsFixed(0);
                  _updateDailyLimit(amount);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? color : (isDark ? const Color(0xFF1E293B) : Colors.white),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? color : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                    ),
                  ),
                  child: Text(
                    '₹${amount.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: isSelected ? Colors.white : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569)),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildSectionHeader(String title, IconData icon, bool isDark, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1);
  }

  Widget _buildDarkModeToggle(BuildContext context, bool isDark, Color primaryColor) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark 
                  ? [const Color(0xFF1E293B), const Color(0xFF334155)]
                  : [Colors.white, const Color(0xFFFAFAFA)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark 
                  ? const Color(0xFF475569) 
                  : primaryColor.withOpacity(0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark 
                    ? Colors.black.withOpacity(0.3) 
                    : primaryColor.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark 
                        ? [const Color(0xFF818CF8), const Color(0xFFA78BFA)]
                        : [const Color(0xFFF59E0B), const Color(0xFFFBBF24)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? const Color(0xFF818CF8) : const Color(0xFFF59E0B)).withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  isDark ? Icons.dark_mode : Icons.light_mode,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dark Mode',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isDark ? 'Easy on the eyes at night' : 'Switch to dark theme',
                      style: TextStyle(
                        color: isDark ? const Color(0xFF94A3B8) : Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Transform.scale(
                scale: 1.1,
                child: Switch(
                  value: themeProvider.isDarkMode,
                  onChanged: (_) => themeProvider.toggleTheme(),
                  activeColor: const Color(0xFF818CF8),
                  activeTrackColor: const Color(0xFF818CF8).withOpacity(0.4),
                  inactiveThumbColor: const Color(0xFFF59E0B),
                  inactiveTrackColor: const Color(0xFFF59E0B).withOpacity(0.3),
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.95, 0.95));
      },
    );
  }

  Widget _buildToggleTile(String title, String subtitle, IconData icon, bool value, Function(bool) onChanged, bool isDark, Color primaryColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark 
                ? Colors.black.withOpacity(0.2) 
                : Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: primaryColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isDark ? const Color(0xFF94A3B8) : Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: primaryColor,
            activeTrackColor: primaryColor.withOpacity(0.4),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms);
  }

  Widget _buildSettingsTile(String title, String subtitle, IconData icon, bool isDark, Color primaryColor, {VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: primaryColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: isDark ? const Color(0xFF94A3B8) : Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.chevron_right, 
                    color: isDark ? const Color(0xFF475569) : Colors.grey.shade400,
                  ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 500.ms);
  }

  Widget _buildTimePicker(String label, String time, bool isDark, Color primaryColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12, left: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                Icons.schedule, 
                size: 18, 
                color: isDark ? const Color(0xFF64748B) : Colors.grey.shade500,
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              time,
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportButton(bool isDark) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.download, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text('Exporting data...'),
              ],
            ),
            backgroundColor: const Color(0xFF3B82F6),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: const EdgeInsets.all(16),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark 
              ? const Color(0xFF1E3A5F) 
              : const Color(0xFF3B82F6).withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFF3B82F6).withOpacity(isDark ? 0.4 : 0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.download, color: const Color(0xFF3B82F6), size: 22),
            const SizedBox(width: 10),
            const Text(
              'Export Data as JSON',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFF3B82F6),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 600.ms);
  }
  
  Widget _buildClearDataButton(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: () => _showClearDataDialog(context, isDark),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark 
              ? const Color(0xFF450A0A) 
              : const Color(0xFFEF4444).withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFEF4444).withOpacity(isDark ? 0.4 : 0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_forever, color: const Color(0xFFEF4444), size: 22),
            const SizedBox(width: 10),
            const Text(
              'Clear All Data',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFFEF4444),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 600.ms);
  }
  
  void _showClearDataDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.warning, color: Color(0xFFEF4444), size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              'Clear All Data?',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1E293B),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          'This will permanently delete all your transactions. This action cannot be undone.',
          style: TextStyle(
            color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark ? const Color(0xFF94A3B8) : Colors.grey.shade600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              // Actually clear all data
              final provider = Provider.of<ExpenseProvider>(context, listen: false);
              await provider.clearAllExpenses();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 20),
                      SizedBox(width: 10),
                      Text('All data cleared'),
                    ],
                  ),
                  backgroundColor: const Color(0xFFEF4444),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  margin: const EdgeInsets.all(16),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Clear', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  
  void _showPrivacyDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.security, color: Color(0xFF22C55E), size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              'Privacy First',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1E293B),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPrivacyPoint('All data stored locally on your device', isDark),
            _buildPrivacyPoint('No data sent to external servers', isDark),
            _buildPrivacyPoint('SMS processed entirely on-device', isDark),
            _buildPrivacyPoint('You control your financial data', isDark),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF22C55E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Got it', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPrivacyPoint(String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF22C55E), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
