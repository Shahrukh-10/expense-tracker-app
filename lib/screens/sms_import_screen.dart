import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../services/sms_service.dart';
import '../widgets/date_range_selector.dart';

class SMSImportScreen extends StatefulWidget {
  const SMSImportScreen({Key? key}) : super(key: key);

  @override
  State<SMSImportScreen> createState() => _SMSImportScreenState();
}

class _SMSImportScreenState extends State<SMSImportScreen> {
  late DateTime _startDate;
  late DateTime _endDate;
  String _selectedQuickFilter = 'Month';

  @override
  void initState() {
    super.initState();
    _endDate = DateTime.now();
    _startDate = DateTime(_endDate.year, _endDate.month, 1); // Default to current month
  }

  void _applyQuickFilter(String filter) {
    final now = DateTime.now();
    
    setState(() {
      _selectedQuickFilter = filter;
      switch (filter) {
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
        case 'All':
          _startDate = DateTime(2020, 1, 1);
          _endDate = now;
          break;
      }
    });
  }

  Future<void> _showCustomDateRangePicker() async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final now = DateTime.now();
    
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      builder: (context, child) {
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: const Color(0xFF6366F1),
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
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
        _selectedQuickFilter = 'Custom';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Import from SMS',
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : const Color(0xFF1E293B),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Date Range',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ).animate().fadeIn(duration: 400.ms),
            const SizedBox(height: 8),
            Text(
              'Choose the period to scan for bank transactions',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? const Color(0xFF94A3B8) : Colors.grey.shade600,
              ),
            ).animate().fadeIn(duration: 500.ms),
            const SizedBox(height: 20),

            // Quick Date Range Selector (same as home screen)
            DateRangeSelector(
              selectedFilter: _selectedQuickFilter,
              startDate: _startDate,
              endDate: _endDate,
              isDark: isDark,
              onQuickFilterTap: _applyQuickFilter,
              onCustomDateTap: _showCustomDateRangePicker,
            ).animate().fadeIn(duration: 450.ms).slideY(begin: 0.1),
            const SizedBox(height: 32),

            // Info text
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark 
                    ? const Color(0xFF1E293B) 
                    : const Color(0xFF6366F1).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark 
                      ? const Color(0xFF334155) 
                      : const Color(0xFF6366F1).withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: isDark ? const Color(0xFF818CF8) : const Color(0xFF6366F1),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'How it works',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildInfoItem('1', 'Scans SMS from all banks', isDark),
                  _buildInfoItem('2', 'Detects credits & debits', isDark),
                  _buildInfoItem('3', 'Groups by account number', isDark),
                  _buildInfoItem('4', 'Auto-categorizes transactions', isDark),
                ],
              ),
            ).animate().fadeIn(delay: 200.ms, duration: 500.ms).slideY(begin: 0.1),
            const SizedBox(height: 24),
            
            // Supported banks
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark 
                    ? const Color(0xFF1E293B) 
                    : const Color(0xFF10B981).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark 
                      ? const Color(0xFF334155) 
                      : const Color(0xFF10B981).withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.account_balance,
                        color: isDark ? const Color(0xFF34D399) : const Color(0xFF10B981),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Supported Banks',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'ICICI', 'HDFC', 'SBI', 'Axis', 'Kotak', 'PNB', 'BOB', 'Canara', 'Union', 'Yes Bank', '+ more'
                    ].map((bank) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isDark 
                            ? const Color(0xFF334155) 
                            : const Color(0xFF10B981).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        bank,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
                        ),
                      ),
                    )).toList(),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 300.ms, duration: 500.ms).slideY(begin: 0.1),
            const SizedBox(height: 32),

            // Import Button
            Consumer<ExpenseProvider>(
              builder: (context, provider, _) {
                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isValidDateRange() && !provider.isLoading
                        ? () async {
                            final smsService = context.read<SMSService>();
                            await provider.autoDetectSMSFromDateRange(
                              _startDate,
                              _endDate,
                              smsService,
                            );
                            
                            if (mounted) {
                              final isSuccess = provider.error != null && 
                                  !provider.error!.contains('Failed') &&
                                  !provider.error!.contains('No transaction');
                              
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      Icon(
                                        isSuccess ? Icons.check_circle : Icons.info_outline,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          provider.error ?? 'Done!',
                                          style: const TextStyle(fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: isSuccess
                                      ? const Color(0xFF22C55E)
                                      : (provider.error?.contains('Failed') == true 
                                          ? const Color(0xFFEF4444) 
                                          : const Color(0xFFF59E0B)),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                              
                              if (isSuccess) {
                                Navigator.pop(context);
                              }
                            }
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: isDark 
                          ? const Color(0xFF334155) 
                          : Colors.grey.shade300,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: provider.isLoading
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isDark ? Colors.white : const Color(0xFF6366F1),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Scanning SMS...',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white70 : Colors.grey.shade600,
                                ),
                              ),
                            ],
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.download, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Import Transactions',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ).animate().fadeIn(delay: 400.ms, duration: 500.ms).scale(begin: const Offset(0.95, 0.95));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String number, String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isDark 
                  ? const Color(0xFF6366F1).withOpacity(0.2) 
                  : const Color(0xFF6366F1).withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark ? const Color(0xFF818CF8) : const Color(0xFF6366F1),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? const Color(0xFF94A3B8) : Colors.grey.shade700,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  bool _isValidDateRange() {
    return _startDate.isBefore(_endDate) || _startDate.isAtSameMomentAs(_endDate);
  }
}
