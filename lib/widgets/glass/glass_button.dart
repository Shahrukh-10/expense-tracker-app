import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Premium Glass Button with glow effect
class GlassButton extends StatefulWidget {
  final String? text;
  final Widget? child;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final Color? glowColor;
  final List<Color>? gradientColors;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final GlassButtonSize size;
  final bool enableHaptics;

  const GlassButton({
    super.key,
    this.text,
    this.child,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.borderRadius = AppTheme.radiusMD,
    this.padding,
    this.width,
    this.height,
    this.glowColor,
    this.gradientColors,
    this.leadingIcon,
    this.trailingIcon,
    this.size = GlassButtonSize.medium,
    this.enableHaptics = true,
  }) : assert(text != null || child != null, 'Either text or child must be provided');

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    
    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (!widget.isDisabled && !widget.isLoading) {
      setState(() => _isPressed = true);
      _controller.forward();
      if (widget.enableHaptics) {
        HapticFeedback.lightImpact();
      }
    }
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveGlowColor = widget.glowColor ?? AppColors.primary;
    final isDisabled = widget.isDisabled || widget.isLoading;
    
    final buttonPadding = widget.padding ?? _getSizePadding();
    final fontSize = _getSizeFontSize();
    final iconSize = _getSizeIconSize();
    
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: _handleTapDown,
            onTapUp: _handleTapUp,
            onTapCancel: _handleTapCancel,
            onTap: isDisabled ? null : () {
              if (widget.enableHaptics) {
                HapticFeedback.mediumImpact();
              }
              widget.onPressed?.call();
            },
            child: AnimatedContainer(
              duration: AppTheme.durationFast,
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                // Gradient background
                gradient: widget.gradientColors != null
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDisabled
                            ? widget.gradientColors!
                                .map((c) => c.withOpacity(0.5))
                                .toList()
                            : widget.gradientColors!,
                      )
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDisabled
                            ? [
                                AppColors.primary.withOpacity(0.5),
                                AppColors.secondary.withOpacity(0.5),
                              ]
                            : AppColors.primaryGradient,
                      ),
                borderRadius: BorderRadius.circular(widget.borderRadius),
                // Border
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.2)
                      : Colors.white.withOpacity(0.5),
                  width: 1,
                ),
                // Glow effect
                boxShadow: isDisabled
                    ? null
                    : [
                        BoxShadow(
                          color: effectiveGlowColor
                              .withOpacity(0.3 * _glowAnimation.value),
                          blurRadius: 20 * _glowAnimation.value,
                          spreadRadius: -5,
                        ),
                        BoxShadow(
                          color: effectiveGlowColor
                              .withOpacity(0.2 * _glowAnimation.value),
                          blurRadius: 40 * _glowAnimation.value,
                          spreadRadius: -10,
                        ),
                      ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: Container(
                    padding: buttonPadding,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Leading icon
                        if (widget.leadingIcon != null && !widget.isLoading) ...[
                          Icon(
                            widget.leadingIcon,
                            color: Colors.white,
                            size: iconSize,
                          ),
                          const SizedBox(width: 8),
                        ],
                        
                        // Loading indicator
                        if (widget.isLoading)
                          SizedBox(
                            width: iconSize,
                            height: iconSize,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white.withOpacity(0.8),
                              ),
                            ),
                          )
                        else if (widget.child != null)
                          widget.child!
                        else
                          Text(
                            widget.text!,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: fontSize,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        
                        // Trailing icon
                        if (widget.trailingIcon != null && !widget.isLoading) ...[
                          const SizedBox(width: 8),
                          Icon(
                            widget.trailingIcon,
                            color: Colors.white,
                            size: iconSize,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  EdgeInsetsGeometry _getSizePadding() {
    switch (widget.size) {
      case GlassButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 14, vertical: 8);
      case GlassButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 12);
      case GlassButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 28, vertical: 16);
    }
  }

  double _getSizeFontSize() {
    switch (widget.size) {
      case GlassButtonSize.small:
        return 13;
      case GlassButtonSize.medium:
        return 14;
      case GlassButtonSize.large:
        return 16;
    }
  }

  double _getSizeIconSize() {
    switch (widget.size) {
      case GlassButtonSize.small:
        return 16;
      case GlassButtonSize.medium:
        return 20;
      case GlassButtonSize.large:
        return 24;
    }
  }
}

enum GlassButtonSize { small, medium, large }

/// Glass Icon Button
class GlassIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color? iconColor;
  final Color? backgroundColor;
  final Color? glowColor;
  final bool showGlow;
  final bool enableHaptics;

  const GlassIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 48,
    this.iconColor,
    this.backgroundColor,
    this.glowColor,
    this.showGlow = false,
    this.enableHaptics = true,
  });

  @override
  State<GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<GlassIconButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveGlowColor = widget.glowColor ?? AppColors.primary;
    
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: (_) {
              _controller.forward();
              if (widget.enableHaptics) {
                HapticFeedback.lightImpact();
              }
            },
            onTapUp: (_) => _controller.reverse(),
            onTapCancel: () => _controller.reverse(),
            onTap: widget.onPressed,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: widget.backgroundColor ??
                    (isDark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.white.withOpacity(0.7)),
                borderRadius: BorderRadius.circular(widget.size / 4),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.15)
                      : Colors.white.withOpacity(0.9),
                ),
                boxShadow: widget.showGlow
                    ? [
                        BoxShadow(
                          color: effectiveGlowColor.withOpacity(0.3),
                          blurRadius: 15,
                          spreadRadius: -3,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Icon(
                  widget.icon,
                  color: widget.iconColor ??
                      (isDark ? Colors.white : AppColors.lightTextPrimary),
                  size: widget.size * 0.45,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Glass FAB (Floating Action Button)
class GlassFAB extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final List<Color>? gradientColors;
  final bool showPulse;
  final String? tooltip;

  const GlassFAB({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 56,
    this.gradientColors,
    this.showPulse = true,
    this.tooltip,
  });

  @override
  State<GlassFAB> createState() => _GlassFABState();
}

class _GlassFABState extends State<GlassFAB>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _tapController;
  late Animation<double> _tapAnimation;

  @override
  void initState() {
    super.initState();
    
    // Pulse animation
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    if (widget.showPulse) {
      _pulseController.repeat(reverse: true);
    }
    
    // Tap animation
    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _tapAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _tapController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _tapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = widget.gradientColors ?? AppColors.primaryGradient;
    
    Widget fab = AnimatedBuilder(
      animation: Listenable.merge([_pulseAnimation, _tapAnimation]),
      builder: (context, child) {
        return Transform.scale(
          scale: _tapAnimation.value,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              borderRadius: BorderRadius.circular(widget.size / 3.5),
              boxShadow: [
                // Base shadow
                BoxShadow(
                  color: gradientColors.first.withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                  spreadRadius: -3,
                ),
                // Pulsing glow
                if (widget.showPulse)
                  BoxShadow(
                    color: gradientColors.first
                        .withOpacity(0.3 * _pulseAnimation.value),
                    blurRadius: 25 + (10 * _pulseAnimation.value),
                    spreadRadius: -3 + (3 * _pulseAnimation.value),
                  ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  widget.onPressed?.call();
                },
                onTapDown: (_) => _tapController.forward(),
                onTapUp: (_) => _tapController.reverse(),
                onTapCancel: () => _tapController.reverse(),
                borderRadius: BorderRadius.circular(widget.size / 3.5),
                child: Center(
                  child: Icon(
                    widget.icon,
                    color: Colors.white,
                    size: widget.size * 0.45,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    
    if (widget.tooltip != null) {
      fab = Tooltip(
        message: widget.tooltip!,
        child: fab,
      );
    }
    
    return fab;
  }
}
