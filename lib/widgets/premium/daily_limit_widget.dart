import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'premium_progress_bar.dart';

/// Premium daily limit widget with liquid fill animation
class PremiumDailyLimitWidget extends StatefulWidget {
  final double spent;
  final double limit;
  final bool compact;
  final VoidCallback? onTap;
  final VoidCallback? onSetLimit;

  const PremiumDailyLimitWidget({
    super.key,
    required this.spent,
    required this.limit,
    this.compact = false,
    this.onTap,
    this.onSetLimit,
  });

  @override
  State<PremiumDailyLimitWidget> createState() => _PremiumDailyLimitWidgetState();
}

class _PremiumDailyLimitWidgetState extends State<PremiumDailyLimitWidget>
    with TickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    // Start pulse animation when over limit
    if (_percentage >= 1.0) {
      _pulseController.repeat(reverse: true);
      _shakeController.forward();
    } else if (_percentage >= 0.8) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(PremiumDailyLimitWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    final oldPercentage = oldWidget.limit > 0 
        ? oldWidget.spent / oldWidget.limit 
        : 0.0;
    
    // Trigger shake when exceeding limit
    if (_percentage >= 1.0 && oldPercentage < 1.0) {
      HapticFeedback.heavyImpact();
      _shakeController.forward(from: 0);
      _pulseController.repeat(reverse: true);
    } else if (_percentage >= 0.8 && oldPercentage < 0.8) {
      HapticFeedback.mediumImpact();
      _pulseController.repeat(reverse: true);
    } else if (_percentage < 0.8 && oldPercentage >= 0.8) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  double get _percentage => widget.limit > 0 ? (widget.spent / widget.limit).clamp(0, 2) : 0;

  Color get _statusColor {
    if (_percentage >= 1.0) return AppColors.danger;
    if (_percentage >= 0.8) return AppColors.warning;
    if (_percentage >= 0.5) return const Color(0xFFF59E0B);
    return AppColors.success;
  }

  List<Color> get _gradientColors {
    if (_percentage >= 1.0) return AppColors.dangerGradient;
    if (_percentage >= 0.8) return AppColors.warningGradient;
    return AppColors.successGradient;
  }

  String get _statusMessage {
    if (widget.limit == 0) return 'Set your daily limit';
    if (_percentage >= 1.0) return 'Limit exceeded!';
    if (_percentage >= 0.8) return 'Approaching limit';
    if (_percentage >= 0.5) return 'On track';
    return 'Great progress!';
  }

  String get _statusEmoji {
    if (widget.limit == 0) return '⚙️';
    if (_percentage >= 1.0) return '🚨';
    if (_percentage >= 0.8) return '⚠️';
    if (_percentage >= 0.5) return '👀';
    return '✅';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (widget.compact) {
      return _buildCompactVersion(isDark);
    }
    
    return _buildFullVersion(isDark);
  }

  Widget _buildFullVersion(bool isDark) {
    return AnimatedBuilder(
      animation: Listenable.merge([_shakeAnimation, _pulseAnimation]),
      builder: (context, child) {
        final shakeOffset = math.sin(_shakeAnimation.value * math.pi * 4) * 5;
        
        return Transform.translate(
          offset: Offset(shakeOffset, 0),
          child: Transform.scale(
            scale: _percentage >= 0.8 ? _pulseAnimation.value : 1.0,
            child: GestureDetector(
              onTap: widget.onTap ?? widget.onSetLimit,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceVariant
                      : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                  border: Border.all(
                    color: _statusColor.withOpacity(0.3),
                    width: 1.5,
                  ),
                  boxShadow: _percentage >= 0.8
                      ? [
                          BoxShadow(
                            color: _statusColor.withOpacity(0.2),
                            blurRadius: 15,
                            spreadRadius: -5,
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              _statusEmoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Daily Limit',
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _statusMessage,
                            style: TextStyle(
                              color: _statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Circular progress
                    Center(
                      child: SizedBox(
                        width: 140,
                        height: 140,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Progress ring
                            PremiumCircularProgress(
                              value: _percentage.clamp(0, 1),
                              size: 140,
                              strokeWidth: 12,
                              gradientColors: _gradientColors,
                              glowColor: _statusColor,
                              showGlow: true,
                            ),
                            // Center content
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '₹${_formatAmount(widget.spent)}',
                                  style: TextStyle(
                                    color: _statusColor,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'of ₹${_formatAmount(widget.limit)}',
                                  style: TextStyle(
                                    color: isDark
                                        ? AppColors.darkTextTertiary
                                        : AppColors.lightTextTertiary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Remaining amount
                    Center(
                      child: Column(
                        children: [
                          Text(
                            widget.limit > widget.spent
                                ? '₹${_formatAmount(widget.limit - widget.spent)} remaining'
                                : '₹${_formatAmount(widget.spent - widget.limit)} over limit',
                            style: TextStyle(
                              color: widget.limit > widget.spent
                                  ? AppColors.success
                                  : AppColors.danger,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${(_percentage * 100).toStringAsFixed(0)}% used',
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.darkTextTertiary
                                  : AppColors.lightTextTertiary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Set limit button if no limit
                    if (widget.limit == 0 && widget.onSetLimit != null) ...[
                      const SizedBox(height: 16),
                      Center(
                        child: TextButton.icon(
                          onPressed: widget.onSetLimit,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Set Daily Limit'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.95, 0.95));
  }

  Widget _buildCompactVersion(bool isDark) {
    return AnimatedBuilder(
      animation: Listenable.merge([_shakeAnimation, _pulseAnimation]),
      builder: (context, child) {
        final shakeOffset = math.sin(_shakeAnimation.value * math.pi * 4) * 3;
        
        return Transform.translate(
          offset: Offset(shakeOffset, 0),
          child: GestureDetector(
            onTap: widget.onTap ?? widget.onSetLimit,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.08)
                    : Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _statusColor.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  // Mini circular progress
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PremiumCircularProgress(
                          value: _percentage.clamp(0, 1),
                          size: 48,
                          strokeWidth: 5,
                          gradientColors: _gradientColors,
                          showGlow: false,
                        ),
                        Text(
                          '${(_percentage * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            color: _statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Daily Limit',
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _statusEmoji,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '₹${_formatAmount(widget.spent)} / ₹${_formatAmount(widget.limit)}',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Remaining
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.limit > widget.spent
                          ? '₹${_formatAmount(widget.limit - widget.spent)}'
                          : '-₹${_formatAmount(widget.spent - widget.limit)}',
                      style: TextStyle(
                        color: _statusColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
}

/// Simple inline daily limit progress
class InlineDailyLimitProgress extends StatelessWidget {
  final double spent;
  final double limit;

  const InlineDailyLimitProgress({
    super.key,
    required this.spent,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
    
    Color color;
    if (percentage >= 1.0) {
      color = AppColors.danger;
    } else if (percentage >= 0.8) {
      color = AppColors.warning;
    } else {
      color = AppColors.success;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Today\'s spending',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 11,
              ),
            ),
            Text(
              '₹${spent.toStringAsFixed(0)} / ₹${limit.toStringAsFixed(0)}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: percentage,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.5),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
