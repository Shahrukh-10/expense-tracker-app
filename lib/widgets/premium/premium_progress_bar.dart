import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Premium liquid fill progress bar
class PremiumProgressBar extends StatefulWidget {
  final double value; // 0.0 to 1.0
  final double height;
  final List<Color>? gradientColors;
  final Color? backgroundColor;
  final double borderRadius;
  final bool showGlow;
  final bool animate;
  final Duration animationDuration;

  const PremiumProgressBar({
    super.key,
    required this.value,
    this.height = 10,
    this.gradientColors,
    this.backgroundColor,
    this.borderRadius = 5,
    this.showGlow = true,
    this.animate = true,
    this.animationDuration = const Duration(milliseconds: 800),
  });

  @override
  State<PremiumProgressBar> createState() => _PremiumProgressBarState();
}

class _PremiumProgressBarState extends State<PremiumProgressBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _previousValue = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    _animation = Tween<double>(begin: 0, end: widget.value).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    if (widget.animate) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(PremiumProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _previousValue = _animation.value;
      _animation = Tween<double>(begin: _previousValue, end: widget.value).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0);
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
    final gradientColors = widget.gradientColors ?? AppColors.primaryGradient;
    final backgroundColor = widget.backgroundColor ??
        (isDark
            ? Colors.white.withOpacity(0.1)
            : Colors.grey.shade200);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final value = widget.animate ? _animation.value : widget.value;
        
        return Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  // Progress fill
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 100),
                    width: constraints.maxWidth * value.clamp(0, 1),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: gradientColors,
                      ),
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                      boxShadow: widget.showGlow
                          ? [
                              BoxShadow(
                                color: gradientColors.first.withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                  ),
                  
                  // Shimmer effect
                  if (value > 0 && value < 1)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: constraints.maxWidth * value.clamp(0, 1),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(widget.borderRadius),
                        child: _ShimmerEffect(
                          width: constraints.maxWidth * value,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _ShimmerEffect extends StatefulWidget {
  final double width;
  
  const _ShimmerEffect({required this.width});

  @override
  State<_ShimmerEffect> createState() => _ShimmerEffectState();
}

class _ShimmerEffectState extends State<_ShimmerEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                Colors.white.withOpacity(0.2),
                Colors.transparent,
              ],
              stops: [
                (_controller.value - 0.3).clamp(0.0, 1.0),
                _controller.value,
                (_controller.value + 0.3).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Circular progress indicator with liquid fill effect
class PremiumCircularProgress extends StatefulWidget {
  final double value; // 0.0 to 1.0
  final double size;
  final double strokeWidth;
  final List<Color>? gradientColors;
  final Color? backgroundColor;
  final Widget? child;
  final bool showGlow;
  final bool animate;
  final Duration animationDuration;
  final Color? glowColor;

  const PremiumCircularProgress({
    super.key,
    required this.value,
    this.size = 120,
    this.strokeWidth = 10,
    this.gradientColors,
    this.backgroundColor,
    this.child,
    this.showGlow = true,
    this.animate = true,
    this.animationDuration = const Duration(milliseconds: 1000),
    this.glowColor,
  });

  @override
  State<PremiumCircularProgress> createState() => _PremiumCircularProgressState();
}

class _PremiumCircularProgressState extends State<PremiumCircularProgress>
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
    _animation = Tween<double>(begin: 0, end: widget.value).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    if (widget.animate) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(PremiumCircularProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _animation = Tween<double>(begin: _animation.value, end: widget.value).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0);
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
    final gradientColors = widget.gradientColors ?? AppColors.primaryGradient;
    final backgroundColor = widget.backgroundColor ??
        (isDark
            ? Colors.white.withOpacity(0.1)
            : Colors.grey.shade200);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final value = widget.animate ? _animation.value : widget.value;
        
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: widget.showGlow
              ? BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (widget.glowColor ?? gradientColors.first)
                          .withOpacity(0.3 * value),
                      blurRadius: 20,
                      spreadRadius: -5,
                    ),
                  ],
                )
              : null,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background circle
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _CircleProgressPainter(
                  value: 1,
                  strokeWidth: widget.strokeWidth,
                  colors: [backgroundColor, backgroundColor],
                  isBackground: true,
                ),
              ),
              
              // Progress circle
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _CircleProgressPainter(
                  value: value.clamp(0, 1),
                  strokeWidth: widget.strokeWidth,
                  colors: gradientColors,
                ),
              ),
              
              // Child
              if (widget.child != null)
                Padding(
                  padding: EdgeInsets.all(widget.strokeWidth + 8),
                  child: widget.child,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CircleProgressPainter extends CustomPainter {
  final double value;
  final double strokeWidth;
  final List<Color> colors;
  final bool isBackground;

  _CircleProgressPainter({
    required this.value,
    required this.strokeWidth,
    required this.colors,
    this.isBackground = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    
    final paint = Paint()
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (isBackground) {
      paint.color = colors.first;
      canvas.drawCircle(center, radius, paint);
    } else {
      // Gradient shader
      paint.shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: colors,
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(Rect.fromCircle(center: center, radius: radius));

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * value,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CircleProgressPainter oldDelegate) {
    return oldDelegate.value != value;
  }
}

/// Semi-circular progress (speedometer style)
class PremiumSemiCircularProgress extends StatefulWidget {
  final double value; // 0.0 to 1.0
  final double size;
  final double strokeWidth;
  final List<Color>? gradientColors;
  final Color? backgroundColor;
  final Widget? centerWidget;
  final String? label;
  final bool animate;

  const PremiumSemiCircularProgress({
    super.key,
    required this.value,
    this.size = 180,
    this.strokeWidth = 14,
    this.gradientColors,
    this.backgroundColor,
    this.centerWidget,
    this.label,
    this.animate = true,
  });

  @override
  State<PremiumSemiCircularProgress> createState() => _PremiumSemiCircularProgressState();
}

class _PremiumSemiCircularProgressState extends State<PremiumSemiCircularProgress>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _animation = Tween<double>(begin: 0, end: widget.value).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    if (widget.animate) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(PremiumSemiCircularProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _animation = Tween<double>(begin: _animation.value, end: widget.value).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0);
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
    final gradientColors = widget.gradientColors ?? AppColors.primaryGradient;
    final backgroundColor = widget.backgroundColor ??
        (isDark
            ? Colors.white.withOpacity(0.1)
            : Colors.grey.shade200);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final value = widget.animate ? _animation.value : widget.value;
        
        return SizedBox(
          width: widget.size,
          height: widget.size / 2 + 20,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              CustomPaint(
                size: Size(widget.size, widget.size / 2 + widget.strokeWidth),
                painter: _SemiCircleProgressPainter(
                  value: value.clamp(0, 1),
                  strokeWidth: widget.strokeWidth,
                  colors: gradientColors,
                  backgroundColor: backgroundColor,
                ),
              ),
              if (widget.centerWidget != null)
                Positioned(
                  bottom: 0,
                  child: widget.centerWidget!,
                ),
              if (widget.label != null)
                Positioned(
                  bottom: widget.size / 4,
                  child: Text(
                    widget.label!,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SemiCircleProgressPainter extends CustomPainter {
  final double value;
  final double strokeWidth;
  final List<Color> colors;
  final Color backgroundColor;

  _SemiCircleProgressPainter({
    required this.value,
    required this.strokeWidth,
    required this.colors,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - strokeWidth / 2);
    final radius = (size.width - strokeWidth) / 2;
    
    // Background arc
    final bgPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi,
      false,
      bgPaint,
    );
    
    // Progress arc
    final progressPaint = Paint()
      ..shader = SweepGradient(
        startAngle: math.pi,
        endAngle: 2 * math.pi,
        colors: colors,
        transform: const GradientRotation(math.pi),
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi * value,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SemiCircleProgressPainter oldDelegate) {
    return oldDelegate.value != value;
  }
}
