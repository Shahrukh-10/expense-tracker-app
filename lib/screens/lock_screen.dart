import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../services/app_lock_service.dart';

/// Lock Screen with PIN entry and biometric support
class LockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;
  
  const LockScreen({Key? key, required this.onUnlocked}) : super(key: key);

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> with SingleTickerProviderStateMixin {
  String _pin = '';
  bool _isLoading = false;
  bool _hasError = false;
  late AnimationController _shakeController;
  
  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    // Try biometric on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryBiometric();
    });
  }
  
  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }
  
  Future<void> _tryBiometric() async {
    final appLock = context.read<AppLockService>();
    if (appLock.isBiometricEnabled) {
      final success = await appLock.authenticateWithBiometric();
      if (success && mounted) {
        widget.onUnlocked();
      }
    }
  }
  
  void _onNumberTap(int number) {
    if (_pin.length >= 4) return;
    
    HapticFeedback.lightImpact();
    setState(() {
      _pin += number.toString();
      _hasError = false;
    });
    
    if (_pin.length == 4) {
      _verifyPin();
    }
  }
  
  void _onDeleteTap() {
    if (_pin.isEmpty) return;
    
    HapticFeedback.lightImpact();
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _hasError = false;
    });
  }
  
  Future<void> _verifyPin() async {
    setState(() => _isLoading = true);

    final appLock = context.read<AppLockService>();
    final success = await appLock.authenticateWithPin(_pin);

    if (!mounted) return;
    if (success) {
      widget.onUnlocked();
    } else {
      HapticFeedback.heavyImpact();
      _shakeController.forward(from: 0);
      setState(() {
        _hasError = true;
        _pin = '';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appLock = context.watch<AppLockService>();
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A1A) : const Color(0xFFF5F7FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            children: [
              const Spacer(flex: 2),
              
              // Logo/Icon
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  ),
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF667EEA).withOpacity(0.4),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: Colors.white,
                  size: 48,
                ),
              ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.8, 0.8)),
              
              const SizedBox(height: 32),
              
              // Title
              Text(
                'Welcome Back',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
              
              const SizedBox(height: 8),
              
              Text(
                _hasError ? 'Incorrect PIN. Try again.' : 'Enter your PIN to continue',
                style: TextStyle(
                  color: _hasError 
                      ? const Color(0xFFEF4444)
                      : (isDark ? Colors.white60 : const Color(0xFF6B7280)),
                  fontSize: 14,
                ),
              ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
              
              const SizedBox(height: 40),
              
              // PIN Dots
              AnimatedBuilder(
                animation: _shakeController,
                builder: (context, child) {
                  final offset = _shakeController.isAnimating
                      ? 10 * (0.5 - _shakeController.value).abs() * 
                        ((_shakeController.value * 10).toInt() % 2 == 0 ? 1 : -1)
                      : 0.0;
                  return Transform.translate(
                    offset: Offset(offset, 0),
                    child: child,
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (index) {
                    final isFilled = index < _pin.length;
                    return Container(
                      width: 20,
                      height: 20,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isFilled
                            ? (_hasError ? const Color(0xFFEF4444) : const Color(0xFF667EEA))
                            : Colors.transparent,
                        border: Border.all(
                          color: _hasError
                              ? const Color(0xFFEF4444)
                              : (isDark ? Colors.white30 : const Color(0xFFD1D5DB)),
                          width: 2,
                        ),
                        boxShadow: isFilled
                            ? [
                                BoxShadow(
                                  color: (_hasError ? const Color(0xFFEF4444) : const Color(0xFF667EEA))
                                      .withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                    ).animate(
                      target: isFilled ? 1 : 0,
                    ).scale(
                      begin: const Offset(0.8, 0.8),
                      end: const Offset(1, 1),
                      duration: 200.ms,
                      curve: Curves.easeOutBack,
                    );
                  }),
                ),
              ),
              
              const Spacer(),
              
              // Number Pad
              _buildNumberPad(isDark),
              
              const SizedBox(height: 24),
              
              // Biometric Button
              if (appLock.isBiometricEnabled)
                GestureDetector(
                  onTap: _tryBiometric,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark 
                          ? Colors.white.withOpacity(0.1)
                          : const Color(0xFF667EEA).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          appLock.availableBiometrics.contains(BiometricType.face)
                              ? Icons.face
                              : Icons.fingerprint,
                          color: const Color(0xFF667EEA),
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Use ${appLock.getBiometricTypeName()}',
                          style: const TextStyle(
                            color: Color(0xFF667EEA),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn(delay: 600.ms, duration: 400.ms),
              
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildNumberPad(bool isDark) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNumberButton(1, isDark),
            _buildNumberButton(2, isDark),
            _buildNumberButton(3, isDark),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNumberButton(4, isDark),
            _buildNumberButton(5, isDark),
            _buildNumberButton(6, isDark),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNumberButton(7, isDark),
            _buildNumberButton(8, isDark),
            _buildNumberButton(9, isDark),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Empty spacer
            const SizedBox(width: 80, height: 80),
            _buildNumberButton(0, isDark),
            _buildDeleteButton(isDark),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 400.ms, duration: 500.ms).slideY(begin: 0.1);
  }
  
  Widget _buildNumberButton(int number, bool isDark) {
    return GestureDetector(
      onTap: () => _onNumberTap(number),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark 
              ? Colors.white.withOpacity(0.1)
              : Colors.white,
          border: Border.all(
            color: isDark 
                ? Colors.white.withOpacity(0.1)
                : const Color(0xFFE5E7EB),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark 
                  ? Colors.black.withOpacity(0.2)
                  : Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            '$number',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1F2937),
              fontSize: 32,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildDeleteButton(bool isDark) {
    return GestureDetector(
      onTap: _onDeleteTap,
      child: Container(
        width: 80,
        height: 80,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(
            Icons.backspace_outlined,
            color: isDark ? Colors.white60 : const Color(0xFF6B7280),
            size: 28,
          ),
        ),
      ),
    );
  }
}
