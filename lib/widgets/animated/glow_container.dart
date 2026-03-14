import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Container with pulsing glow effect
class GlowContainer extends StatefulWidget {
  final Widget child;
  final Color? glowColor;
  final double glowIntensity;
  final double glowRadius;
  final bool animate;
  final Duration animationDuration;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? backgroundColor;
  final BoxBorder? border;

  const GlowContainer({
    super.key,
    required this.child,
    this.glowColor,
    this.glowIntensity = 0.4,
    this.glowRadius = 20,
    this.animate = true,
    this.animationDuration = const Duration(milliseconds: 1500),
    this.padding,
    this.margin,
    this.borderRadius = AppTheme.radiusXL,
    this.backgroundColor,
    this.border,
  });

  @override
  State<GlowContainer> createState() => _GlowContainerState();
}

class _GlowContainerState extends State<GlowContainer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    _animation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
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
    final effectiveBackgroundColor = widget.backgroundColor ??
        (isDark
            ? AppColors.darkSurface
            : AppColors.lightSurface);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          margin: widget.margin,
          padding: widget.padding,
          decoration: BoxDecoration(
            color: effectiveBackgroundColor,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: widget.border,
            boxShadow: [
              // Base shadow
              BoxShadow(
                color: effectiveGlowColor
                    .withOpacity(widget.glowIntensity * _animation.value * 0.3),
                blurRadius: widget.glowRadius * _animation.value,
                spreadRadius: -5,
              ),
              // Extended glow
              BoxShadow(
                color: effectiveGlowColor
                    .withOpacity(widget.glowIntensity * _animation.value * 0.15),
                blurRadius: widget.glowRadius * 2 * _animation.value,
                spreadRadius: -10,
              ),
            ],
          ),
          child: widget.child,
        );
      },
    );
  }
}

/// Gradient glow container with animated border
class GradientGlowContainer extends StatefulWidget {
  final Widget child;
  final List<Color>? gradientColors;
  final double glowIntensity;
  final bool animate;
  final Duration animationDuration;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double borderWidth;
  final Color? backgroundColor;

  const GradientGlowContainer({
    super.key,
    required this.child,
    this.gradientColors,
    this.glowIntensity = 0.4,
    this.animate = true,
    this.animationDuration = const Duration(seconds: 3),
    this.padding,
    this.margin,
    this.borderRadius = AppTheme.radiusXL,
    this.borderWidth = 2,
    this.backgroundColor,
  });

  @override
  State<GradientGlowContainer> createState() => _GradientGlowContainerState();
}

class _GradientGlowContainerState extends State<GradientGlowContainer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = widget.gradientColors ?? AppColors.primaryGradient;
    final effectiveBackgroundColor = widget.backgroundColor ??
        (isDark
            ? AppColors.darkSurface
            : AppColors.lightSurface);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          margin: widget.margin,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: SweepGradient(
              startAngle: 0,
              endAngle: 3.14159 * 2,
              colors: [...colors, colors.first],
              transform: GradientRotation(_controller.value * 3.14159 * 2),
            ),
            boxShadow: [
              BoxShadow(
                color: colors.first.withOpacity(widget.glowIntensity * 0.5),
                blurRadius: 15,
                spreadRadius: -5,
              ),
              BoxShadow(
                color: colors.last.withOpacity(widget.glowIntensity * 0.3),
                blurRadius: 25,
                spreadRadius: -8,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(widget.borderWidth),
            child: Container(
              padding: widget.padding,
              decoration: BoxDecoration(
                color: effectiveBackgroundColor,
                borderRadius: BorderRadius.circular(
                  widget.borderRadius - widget.borderWidth,
                ),
              ),
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}

/// Success glow container (green pulse)
class SuccessGlowContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final bool animate;

  const SuccessGlowContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = AppTheme.radiusXL,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    return GlowContainer(
      glowColor: AppColors.success,
      glowIntensity: 0.5,
      animate: animate,
      padding: padding,
      margin: margin,
      borderRadius: borderRadius,
      child: child,
    );
  }
}

/// Danger glow container (red pulse)
class DangerGlowContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final bool animate;

  const DangerGlowContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = AppTheme.radiusXL,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    return GlowContainer(
      glowColor: AppColors.danger,
      glowIntensity: 0.5,
      animate: animate,
      padding: padding,
      margin: margin,
      borderRadius: borderRadius,
      child: child,
    );
  }
}

/// Warning glow container (amber pulse)
class WarningGlowContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final bool animate;

  const WarningGlowContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = AppTheme.radiusXL,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    return GlowContainer(
      glowColor: AppColors.warning,
      glowIntensity: 0.5,
      animate: animate,
      padding: padding,
      margin: margin,
      borderRadius: borderRadius,
      child: child,
    );
  }
}

/// Glow circle widget (for avatars, icons)
class GlowCircle extends StatefulWidget {
  final Widget child;
  final double size;
  final Color? glowColor;
  final double glowIntensity;
  final bool animate;
  final Duration animationDuration;
  final Color? backgroundColor;
  final Gradient? backgroundGradient;

  const GlowCircle({
    super.key,
    required this.child,
    this.size = 60,
    this.glowColor,
    this.glowIntensity = 0.4,
    this.animate = true,
    this.animationDuration = const Duration(milliseconds: 1500),
    this.backgroundColor,
    this.backgroundGradient,
  });

  @override
  State<GlowCircle> createState() => _GlowCircleState();
}

class _GlowCircleState extends State<GlowCircle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    _animation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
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
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.backgroundGradient == null
                ? (widget.backgroundColor ??
                    (isDark
                        ? AppColors.darkSurfaceVariant
                        : AppColors.lightSurfaceVariant))
                : null,
            gradient: widget.backgroundGradient,
            boxShadow: [
              BoxShadow(
                color: effectiveGlowColor
                    .withOpacity(widget.glowIntensity * _animation.value * 0.4),
                blurRadius: 15 * _animation.value,
                spreadRadius: -3,
              ),
              BoxShadow(
                color: effectiveGlowColor
                    .withOpacity(widget.glowIntensity * _animation.value * 0.2),
                blurRadius: 30 * _animation.value,
                spreadRadius: -6,
              ),
            ],
          ),
          child: Center(child: widget.child),
        );
      },
    );
  }
}
