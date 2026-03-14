import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// Slowly shifting animated gradient background
class AnimatedGradient extends StatefulWidget {
  final Widget? child;
  final List<Color>? colors;
  final Duration duration;
  final Alignment begin;
  final Alignment end;

  const AnimatedGradient({
    super.key,
    this.child,
    this.colors,
    this.duration = const Duration(seconds: 5),
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
  });

  @override
  State<AnimatedGradient> createState() => _AnimatedGradientState();
}

class _AnimatedGradientState extends State<AnimatedGradient>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Color> _colors;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _colors = widget.colors ??
        [
          AppColors.primary,
          AppColors.secondary,
          AppColors.cyan,
          AppColors.pink,
          AppColors.primary,
        ];

    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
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
        final progress = _controller.value;
        
        // Calculate current and next color indices
        final segmentSize = 1.0 / (_colors.length - 1);
        final segment = (progress / segmentSize).floor();
        final localProgress = (progress - (segment * segmentSize)) / segmentSize;
        
        final color1Index = segment % _colors.length;
        final color2Index = (segment + 1) % _colors.length;
        
        final currentColor1 = Color.lerp(
          _colors[color1Index],
          _colors[color2Index],
          localProgress,
        )!;
        
        final nextIndex1 = (color1Index + 1) % _colors.length;
        final nextIndex2 = (color2Index + 1) % _colors.length;
        
        final currentColor2 = Color.lerp(
          _colors[nextIndex1],
          _colors[nextIndex2],
          localProgress,
        )!;

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: widget.begin,
              end: widget.end,
              colors: [currentColor1, currentColor2],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

/// Animated radial gradient
class AnimatedRadialGradient extends StatefulWidget {
  final Widget? child;
  final List<Color>? colors;
  final Duration duration;
  final double radius;

  const AnimatedRadialGradient({
    super.key,
    this.child,
    this.colors,
    this.duration = const Duration(seconds: 8),
    this.radius = 1.5,
  });

  @override
  State<AnimatedRadialGradient> createState() => _AnimatedRadialGradientState();
}

class _AnimatedRadialGradientState extends State<AnimatedRadialGradient>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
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
    final colors = widget.colors ??
        (isDark
            ? [
                AppColors.primary.withOpacity(0.2),
                AppColors.secondary.withOpacity(0.15),
                AppColors.darkBackground,
              ]
            : [
                AppColors.primary.withOpacity(0.1),
                AppColors.secondary.withOpacity(0.08),
                AppColors.lightBackground,
              ]);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final angle = _controller.value * 2 * math.pi;
        
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(
                math.cos(angle) * 0.5,
                math.sin(angle) * 0.5,
              ),
              radius: widget.radius + math.sin(angle * 2) * 0.3,
              colors: colors,
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

/// Sweep gradient animation (rotating colors)
class AnimatedSweepGradient extends StatefulWidget {
  final Widget? child;
  final List<Color>? colors;
  final Duration duration;

  const AnimatedSweepGradient({
    super.key,
    this.child,
    this.colors,
    this.duration = const Duration(seconds: 4),
  });

  @override
  State<AnimatedSweepGradient> createState() => _AnimatedSweepGradientState();
}

class _AnimatedSweepGradientState extends State<AnimatedSweepGradient>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors ??
        [
          AppColors.primary.withOpacity(0.3),
          AppColors.secondary.withOpacity(0.2),
          AppColors.cyan.withOpacity(0.1),
          Colors.transparent,
        ];

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: SweepGradient(
              colors: colors,
              transform: GradientRotation(_controller.value * 2 * math.pi),
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

/// Shimmer effect overlay
class ShimmerOverlay extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Color? shimmerColor;
  final double width;

  const ShimmerOverlay({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1500),
    this.shimmerColor,
    this.width = 0.3,
  });

  @override
  State<ShimmerOverlay> createState() => _ShimmerOverlayState();
}

class _ShimmerOverlayState extends State<ShimmerOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shimmerColor = widget.shimmerColor ?? Colors.white.withOpacity(0.3);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            final position = _controller.value * (1 + widget.width * 2) - widget.width;
            
            return LinearGradient(
              colors: [
                Colors.transparent,
                shimmerColor,
                Colors.transparent,
              ],
              stops: [
                math.max(0, position - widget.width),
                position.clamp(0.0, 1.0),
                math.min(1, position + widget.width),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: widget.child,
        );
      },
    );
  }
}

/// Gradient border animation
class AnimatedGradientBorder extends StatefulWidget {
  final Widget child;
  final List<Color>? colors;
  final Duration duration;
  final double borderRadius;
  final double strokeWidth;

  const AnimatedGradientBorder({
    super.key,
    required this.child,
    this.colors,
    this.duration = const Duration(seconds: 3),
    this.borderRadius = 16,
    this.strokeWidth = 2,
  });

  @override
  State<AnimatedGradientBorder> createState() => _AnimatedGradientBorderState();
}

class _AnimatedGradientBorderState extends State<AnimatedGradientBorder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors ??
        [
          AppColors.primary,
          AppColors.secondary,
          AppColors.cyan,
          AppColors.pink,
          AppColors.primary,
        ];

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _GradientBorderPainter(
            progress: _controller.value,
            colors: colors,
            borderRadius: widget.borderRadius,
            strokeWidth: widget.strokeWidth,
          ),
          child: Padding(
            padding: EdgeInsets.all(widget.strokeWidth),
            child: widget.child,
          ),
        );
      },
    );
  }
}

class _GradientBorderPainter extends CustomPainter {
  final double progress;
  final List<Color> colors;
  final double borderRadius;
  final double strokeWidth;

  _GradientBorderPainter({
    required this.progress,
    required this.colors,
    required this.borderRadius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    
    final paint = Paint()
      ..shader = SweepGradient(
        colors: colors,
        transform: GradientRotation(progress * 2 * math.pi),
      ).createShader(rect)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(borderRadius),
    );

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _GradientBorderPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
