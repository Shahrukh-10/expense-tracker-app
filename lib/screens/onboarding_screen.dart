import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/glass/glass_button.dart';

/// Premium onboarding screen with static glassmorphism background
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({
    super.key,
    required this.onComplete,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: 'Track Every Expense',
      description: 'Automatically detect transactions from SMS and keep track of all your spending in one place.',
      icon: Icons.receipt_long_rounded,
      emoji: '💰',
      gradientColors: [const Color(0xFF667EEA), const Color(0xFF764BA2)],
    ),
    OnboardingPage(
      title: 'Smart Analytics',
      description: 'Get insights into your spending patterns with beautiful charts and AI-powered analysis.',
      icon: Icons.insights_rounded,
      emoji: '📊',
      gradientColors: [const Color(0xFF10B981), const Color(0xFF059669)],
    ),
    OnboardingPage(
      title: 'Set Budgets & Goals',
      description: 'Create daily and monthly budgets, track your progress, and achieve your financial goals.',
      icon: Icons.savings_rounded,
      emoji: '🎯',
      gradientColors: [const Color(0xFFF59E0B), const Color(0xFFD97706)],
    ),
    OnboardingPage(
      title: 'Stay in Control',
      description: 'Get alerts when you\'re overspending and celebrate when you stay under budget!',
      icon: Icons.notifications_active_rounded,
      emoji: '🔔',
      gradientColors: [const Color(0xFFEC4899), const Color(0xFFDB2777)],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      widget.onComplete();
    }
  }

  void _skip() {
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentColors = _pages[_currentPage].gradientColors;
    
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Stack(
        children: [
          // Static gradient background that changes with page
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        AppColors.darkBackground,
                        currentColors[0].withOpacity(0.08),
                        AppColors.darkBackground,
                      ]
                    : [
                        AppColors.lightBackground,
                        currentColors[0].withOpacity(0.05),
                        AppColors.lightBackground,
                      ],
              ),
            ),
          ),
          
          // Content
          SafeArea(
            child: Column(
              children: [
                // Skip button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (_currentPage < _pages.length - 1)
                        TextButton(
                          onPressed: _skip,
                          child: Text(
                            'Skip',
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white70
                                  : AppColors.lightTextSecondary,
                              fontSize: 16,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                
                // Page content
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                      HapticFeedback.selectionClick();
                    },
                    itemCount: _pages.length,
                    itemBuilder: (context, index) {
                      return _buildPage(_pages[index], isDark);
                    },
                  ),
                ),
                
                // Bottom section
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Page indicator
                      _buildPageIndicator(isDark),
                      
                      const SizedBox(height: 32),
                      
                      // Action button
                      SizedBox(
                        width: double.infinity,
                        child: GlassButton(
                          text: _currentPage == _pages.length - 1
                              ? 'Get Started'
                              : 'Continue',
                          onPressed: _nextPage,
                          trailingIcon: _currentPage == _pages.length - 1
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                          gradientColors: _pages[_currentPage].gradientColors,
                          size: GlassButtonSize.large,
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(OnboardingPage page, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon/Illustration
          _buildIllustration(page, isDark)
              .animate(key: ValueKey(page.title))
              .scale(begin: const Offset(0.8, 0.8), curve: Curves.elasticOut, duration: 600.ms)
              .fadeIn(duration: 400.ms),
          
          const SizedBox(height: 48),
          
          // Title
          Text(
            page.title,
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ).animate(key: ValueKey('${page.title}_title'))
              .fadeIn(delay: 100.ms, duration: 400.ms)
              .slideY(begin: 0.2, curve: Curves.easeOut),
          
          const SizedBox(height: 16),
          
          // Description
          Text(
            page.description,
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
              fontSize: 16,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ).animate(key: ValueKey('${page.title}_desc'))
              .fadeIn(delay: 200.ms, duration: 400.ms)
              .slideY(begin: 0.2, curve: Curves.easeOut),
        ],
      ),
    );
  }

  Widget _buildIllustration(OnboardingPage page, bool isDark) {
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            page.gradientColors[0].withOpacity(0.2),
            page.gradientColors[1].withOpacity(0.1),
          ],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: page.gradientColors[0].withOpacity(0.3),
            blurRadius: 40,
            spreadRadius: -10,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Inner circle
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: page.gradientColors,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: page.gradientColors[0].withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
              ],
            ),
          ),
          // Emoji or icon
          if (page.emoji != null)
            Text(
              page.emoji!,
              style: const TextStyle(fontSize: 64),
            )
          else
            Icon(
              page.icon,
              color: Colors.white,
              size: 64,
            ),
          // Decorative dots
          Positioned(
            top: 20,
            right: 30,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            left: 25,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicator(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        final isActive = index == _currentPage;
        final page = _pages[_currentPage];
        
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 32 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive
                ? page.gradientColors[0]
                : (isDark
                    ? Colors.white.withOpacity(0.2)
                    : Colors.grey.shade300),
            borderRadius: BorderRadius.circular(4),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: page.gradientColors[0].withOpacity(0.5),
                      blurRadius: 8,
                      spreadRadius: -2,
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}

class OnboardingPage {
  final String title;
  final String description;
  final IconData icon;
  final String? emoji;
  final List<Color> gradientColors;

  const OnboardingPage({
    required this.title,
    required this.description,
    required this.icon,
    this.emoji,
    required this.gradientColors,
  });
}

/// Quick onboarding for returning users
class QuickOnboarding extends StatelessWidget {
  final VoidCallback onComplete;
  final String title;
  final String description;

  const QuickOnboarding({
    super.key,
    required this.onComplete,
    this.title = 'Welcome Back!',
    this.description = 'We\'ve made some improvements since your last visit.',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: AppColors.primaryGradient,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: -5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.waving_hand_rounded,
                  color: Colors.white,
                  size: 48,
                ),
              ).animate()
                  .scale(begin: const Offset(0.5, 0.5), curve: Curves.elasticOut, duration: 600.ms)
                  .fadeIn(),
              
              const SizedBox(height: 40),
              
              Text(
                title,
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2),
              
              const SizedBox(height: 12),
              
              Text(
                description,
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                  fontSize: 16,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.2),
              
              const SizedBox(height: 48),
              
              SizedBox(
                width: double.infinity,
                child: GlassButton(
                  text: 'Continue',
                  onPressed: onComplete,
                  trailingIcon: Icons.arrow_forward_rounded,
                  size: GlassButtonSize.large,
                ),
              ).animate(delay: 400.ms).fadeIn().scale(begin: const Offset(0.9, 0.9)),
            ],
          ),
        ),
      ),
    );
  }
}
