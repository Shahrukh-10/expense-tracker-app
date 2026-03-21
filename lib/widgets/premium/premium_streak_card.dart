import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../glass/glass_card.dart';

/// Premium streak card with fire animation
class PremiumStreakCard extends StatefulWidget {
  final int currentStreak;
  final int longestStreak;
  final bool isActive;
  final double? totalSaved;
  final int? daysUnderBudget;
  final VoidCallback? onTap;

  const PremiumStreakCard({
    super.key,
    required this.currentStreak,
    this.longestStreak = 0,
    this.isActive = true,
    this.totalSaved,
    this.daysUnderBudget,
    this.onTap,
  });

  @override
  State<PremiumStreakCard> createState() => _PremiumStreakCardState();
}

class _PremiumStreakCardState extends State<PremiumStreakCard>
    with TickerProviderStateMixin {
  late AnimationController _fireController;
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    
    _fireController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    
    _glowAnimation = Tween<double>(begin: 0.3, end: 0.6).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
    
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
    
    // Celebrate milestones
    if (widget.currentStreak > 0 && widget.currentStreak % 7 == 0) {
      Future.delayed(const Duration(milliseconds: 500), () {
        _confettiController.play();
      });
    }
  }

  @override
  void dispose() {
    _fireController.dispose();
    _glowController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  String _getStreakEmoji() {
    if (widget.currentStreak == 0) return '💤';
    if (widget.currentStreak >= 30) return '🏆';
    if (widget.currentStreak >= 21) return '💎';
    if (widget.currentStreak >= 14) return '⭐';
    if (widget.currentStreak >= 7) return '🔥';
    if (widget.currentStreak >= 3) return '✨';
    return '🌱';
  }

  String _getStreakMessage() {
    if (widget.currentStreak == 0) return 'Start your streak!';
    if (widget.currentStreak >= 30) return 'Legendary saver!';
    if (widget.currentStreak >= 21) return 'Diamond hands!';
    if (widget.currentStreak >= 14) return 'On fire!';
    if (widget.currentStreak >= 7) return 'Crushing it!';
    if (widget.currentStreak >= 3) return 'Keep going!';
    return 'Great start!';
  }

  Color _getStreakColor() {
    if (widget.currentStreak >= 30) return const Color(0xFFFFD700); // Gold
    if (widget.currentStreak >= 21) return const Color(0xFF00D9FF); // Diamond
    if (widget.currentStreak >= 14) return AppColors.warning; // Orange
    if (widget.currentStreak >= 7) return AppColors.danger; // Red/Fire
    if (widget.currentStreak >= 3) return AppColors.primary; // Purple
    return AppColors.success; // Green
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final streakColor = _getStreakColor();
    
    return Stack(
      children: [
        GestureDetector(
          onTap: widget.onTap,
          child: AnimatedBuilder(
            animation: _glowAnimation,
            builder: (context, child) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      streakColor.withOpacity(0.15),
                      streakColor.withOpacity(0.08),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                  border: Border.all(
                    color: streakColor.withOpacity(0.3),
                    width: 1.5,
                  ),
                  boxShadow: widget.isActive && widget.currentStreak > 0
                      ? [
                          BoxShadow(
                            color: streakColor.withOpacity(_glowAnimation.value * 0.4),
                            blurRadius: 20,
                            spreadRadius: -5,
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    // Streak badge
                    _buildStreakBadge(streakColor, isDark),
                    
                    const SizedBox(width: 16),
                    
                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '${widget.currentStreak} Day Streak',
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.lightTextPrimary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _getStreakEmoji(),
                                style: const TextStyle(fontSize: 20),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getStreakMessage(),
                            style: TextStyle(
                              color: streakColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          if (widget.longestStreak > widget.currentStreak) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Best: ${widget.longestStreak} days',
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.darkTextTertiary
                                    : AppColors.lightTextTertiary,
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                        ],
                      ),
                    ),
                    
                    // Stats
                    if (widget.totalSaved != null || widget.daysUnderBudget != null)
                      _buildStats(isDark, streakColor),
                  ],
                ),
              );
            },
          ),
        ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2),
        
        // Confetti
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              particleDrag: 0.05,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              gravity: 0.2,
              shouldLoop: false,
              colors: [
                streakColor,
                AppColors.success,
                AppColors.warning,
                Colors.white,
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStreakBadge(Color color, bool isDark) {
    return AnimatedBuilder(
      animation: _fireController,
      builder: (context, child) {
        final scale = 1.0 + (_fireController.value < 0.5 
            ? _fireController.value * 0.1 
            : (1 - _fireController.value) * 0.1);
        
        return Transform.scale(
          scale: widget.isActive ? scale : 1.0,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  color.withOpacity(0.3),
                  color.withOpacity(0.1),
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: widget.isActive && widget.currentStreak > 0
                  ? [
                      BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 15,
                        spreadRadius: -5,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                _getStreakEmoji(),
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStats(bool isDark, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (widget.totalSaved != null) ...[
          Text(
            '₹${_formatAmount(widget.totalSaved!)}',
            style: TextStyle(
              color: AppColors.success,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'saved',
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.lightTextTertiary,
              fontSize: 11,
            ),
          ),
        ],
        if (widget.daysUnderBudget != null) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: color,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                '${widget.daysUnderBudget}/30',
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ],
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

/// Compact streak badge for use in headers
class CompactStreakBadge extends StatelessWidget {
  final int streak;
  final bool showLabel;
  final double size;

  const CompactStreakBadge({
    super.key,
    required this.streak,
    this.showLabel = true,
    this.size = 32,
  });

  String _getEmoji() {
    if (streak >= 30) return '🏆';
    if (streak >= 14) return '🔥';
    if (streak >= 7) return '⭐';
    if (streak >= 3) return '✨';
    return '🌱';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (streak == 0) return const SizedBox.shrink();
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: showLabel ? 10 : 6,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.1)
            : AppColors.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.warning.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _getEmoji(),
            style: TextStyle(fontSize: size * 0.6),
          ),
          if (showLabel) ...[
            const SizedBox(width: 4),
            Text(
              '$streak',
              style: TextStyle(
                color: AppColors.warning,
                fontSize: size * 0.45,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Streak milestone celebration overlay
class StreakCelebration extends StatefulWidget {
  final int streak;
  final VoidCallback onDismiss;

  const StreakCelebration({
    super.key,
    required this.streak,
    required this.onDismiss,
  });

  @override
  State<StreakCelebration> createState() => _StreakCelebrationState();
}

class _StreakCelebrationState extends State<StreakCelebration> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    _confettiController.play();
    
    // Auto-dismiss after animation
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  String _getMilestoneTitle() {
    if (widget.streak >= 30) return '🏆 LEGENDARY!';
    if (widget.streak >= 21) return '💎 DIAMOND SAVER!';
    if (widget.streak >= 14) return '🔥 ON FIRE!';
    if (widget.streak >= 7) return '⭐ AMAZING WEEK!';
    return '✨ GREAT JOB!';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onDismiss,
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: Stack(
          children: [
            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                particleDrag: 0.05,
                emissionFrequency: 0.05,
                numberOfParticles: 30,
                gravity: 0.1,
                shouldLoop: false,
                colors: const [
                  Color(0xFFFFD700),
                  Color(0xFFFF6B6B),
                  Color(0xFF667EEA),
                  Color(0xFF10B981),
                  Colors.white,
                ],
              ),
            ),
            
            // Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _getMilestoneTitle(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ).animate()
                      .scale(begin: const Offset(0.5, 0.5), curve: Curves.elasticOut)
                      .fadeIn(),
                  
                  const SizedBox(height: 16),
                  
                  Text(
                    '${widget.streak} Day Streak',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 24,
                    ),
                  ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.3),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    'Tap to continue',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 14,
                    ),
                  ).animate(delay: 1000.ms).fadeIn(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
