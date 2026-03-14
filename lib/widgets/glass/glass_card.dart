import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Premium Glass Card with frosted glass effect and gradient border
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final double borderRadius;
  final double blurAmount;
  final Color? glowColor;
  final double glowIntensity;
  final bool showBorder;
  final Gradient? borderGradient;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool enableHoverEffect;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.borderRadius = AppTheme.radiusXL,
    this.blurAmount = AppTheme.glassBlur,
    this.glowColor,
    this.glowIntensity = 0.0,
    this.showBorder = true,
    this.borderGradient,
    this.onTap,
    this.onLongPress,
    this.enableHoverEffect = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final effectiveGlowColor = glowColor ?? AppColors.primary;
    
    Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: blurAmount / 2,
          sigmaY: blurAmount / 2,
        ),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            // Glass background
            color: isDark
                ? Colors.white.withOpacity(AppTheme.glassOpacity)
                : Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(borderRadius),
            // Gradient border
            border: showBorder
                ? Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(AppTheme.glassBorderOpacity)
                        : Colors.white.withOpacity(0.9),
                    width: 1.5,
                  )
                : null,
            // Glow effect
            boxShadow: [
              // Ambient shadow
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.3)
                    : Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 10),
                spreadRadius: -5,
              ),
              // Glow
              if (glowIntensity > 0) ...[
                BoxShadow(
                  color: effectiveGlowColor.withOpacity(0.3 * glowIntensity),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
                BoxShadow(
                  color: effectiveGlowColor.withOpacity(0.15 * glowIntensity),
                  blurRadius: 40,
                  spreadRadius: -10,
                ),
              ],
            ],
          ),
          child: Stack(
            children: [
              // Subtle highlight at top
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 1,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(borderRadius),
                    ),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(isDark ? 0.1 : 0.5),
                        Colors.white.withOpacity(isDark ? 0.05 : 0.2),
                      ],
                    ),
                  ),
                ),
              ),
              // Content
              Padding(
                padding: padding ?? const EdgeInsets.all(AppTheme.spacing16),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );

    // Wrap with gradient border if provided
    if (borderGradient != null) {
      card = _GradientBorderWrapper(
        borderRadius: borderRadius,
        gradient: borderGradient!,
        strokeWidth: 1.5,
        child: card,
      );
    }

    // Wrap with margin
    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }

    // Wrap with gesture detector if interactive
    if (onTap != null || onLongPress != null) {
      card = GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: card,
      );
    }

    return card;
  }
}

/// Glass card with animated gradient border
class AnimatedGlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final double borderRadius;
  final List<Color> gradientColors;
  final Duration animationDuration;
  final VoidCallback? onTap;

  const AnimatedGlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.borderRadius = AppTheme.radiusXL,
    this.gradientColors = const [
      Color(0xFF667EEA),
      Color(0xFF764BA2),
      Color(0xFFEC4899),
      Color(0xFF667EEA),
    ],
    this.animationDuration = const Duration(seconds: 3),
    this.onTap,
  });

  @override
  State<AnimatedGlassCard> createState() => _AnimatedGlassCardState();
}

class _AnimatedGlassCardState extends State<AnimatedGlassCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return GestureDetector(
          onTap: widget.onTap,
          child: Container(
            margin: widget.margin,
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              gradient: SweepGradient(
                startAngle: 0,
                endAngle: 3.14159 * 2,
                center: Alignment.center,
                colors: widget.gradientColors,
                transform: GradientRotation(_controller.value * 3.14159 * 2),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(2), // Border width
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.borderRadius - 2),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: widget.padding ?? const EdgeInsets.all(AppTheme.spacing16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.black.withOpacity(0.7)
                          : Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(widget.borderRadius - 2),
                    ),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Gradient border wrapper
class _GradientBorderWrapper extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final Gradient gradient;
  final double strokeWidth;

  const _GradientBorderWrapper({
    required this.child,
    required this.borderRadius,
    required this.gradient,
    this.strokeWidth = 2,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GradientBorderPainter(
        gradient: gradient,
        strokeWidth: strokeWidth,
        borderRadius: borderRadius,
      ),
      child: child,
    );
  }
}

class _GradientBorderPainter extends CustomPainter {
  final Gradient gradient;
  final double strokeWidth;
  final double borderRadius;

  _GradientBorderPainter({
    required this.gradient,
    required this.strokeWidth,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(borderRadius),
    );

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Compact glass container for smaller elements
class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = AppTheme.radiusMD,
    this.backgroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: padding ?? const EdgeInsets.symmetric(
        horizontal: AppTheme.spacing12,
        vertical: AppTheme.spacing8,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ??
            (isDark
                ? Colors.white.withOpacity(0.08)
                : Colors.white.withOpacity(0.7)),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ??
              (isDark
                  ? Colors.white.withOpacity(0.15)
                  : Colors.white.withOpacity(0.9)),
        ),
      ),
      child: child,
    );
  }
}
