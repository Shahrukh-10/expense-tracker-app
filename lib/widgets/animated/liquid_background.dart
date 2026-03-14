import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// Animated liquid background with floating orbs/blobs
class LiquidBackground extends StatefulWidget {
  final Widget? child;
  final List<Color>? colors;
  final int orbCount;
  final double minOrbSize;
  final double maxOrbSize;
  final double opacity;
  final bool animate;
  final Duration animationDuration;

  const LiquidBackground({
    super.key,
    this.child,
    this.colors,
    this.orbCount = 3,
    this.minOrbSize = 100,
    this.maxOrbSize = 300,
    this.opacity = 0.5,
    this.animate = true,
    this.animationDuration = const Duration(seconds: 8),
  });

  @override
  State<LiquidBackground> createState() => _LiquidBackgroundState();
}

class _LiquidBackgroundState extends State<LiquidBackground>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;
  final List<_OrbData> _orbs = [];
  final _random = math.Random();

  @override
  void initState() {
    super.initState();
    _initOrbs();
  }

  void _initOrbs() {
    final colors = widget.colors ??
        [
          AppColors.primary.withOpacity(widget.opacity),
          AppColors.secondary.withOpacity(widget.opacity),
          AppColors.cyan.withOpacity(widget.opacity * 0.7),
          AppColors.pink.withOpacity(widget.opacity * 0.5),
        ];

    _controllers = [];
    _animations = [];
    _orbs.clear();

    for (int i = 0; i < widget.orbCount; i++) {
      final controller = AnimationController(
        vsync: this,
        duration: Duration(
          milliseconds: widget.animationDuration.inMilliseconds +
              (_random.nextInt(4000) - 2000),
        ),
      );

      final animation = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      );

      _controllers.add(controller);
      _animations.add(animation);

      if (widget.animate) {
        controller.repeat(reverse: true);
      }

      _orbs.add(_OrbData(
        color: colors[i % colors.length],
        startX: _random.nextDouble(),
        startY: _random.nextDouble(),
        endX: _random.nextDouble(),
        endY: _random.nextDouble(),
        size: widget.minOrbSize +
            _random.nextDouble() * (widget.maxOrbSize - widget.minOrbSize),
        blur: 60 + _random.nextDouble() * 40,
      ));
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Orbs
        ..._orbs.asMap().entries.map((entry) {
          final index = entry.key;
          final orb = entry.value;
          return AnimatedBuilder(
            animation: _animations[index],
            builder: (context, child) {
              final progress = _animations[index].value;
              final x = orb.startX + (orb.endX - orb.startX) * progress;
              final y = orb.startY + (orb.endY - orb.startY) * progress;
              
              return Positioned(
                left: x * MediaQuery.of(context).size.width - orb.size / 2,
                top: y * MediaQuery.of(context).size.height - orb.size / 2,
                child: Container(
                  width: orb.size,
                  height: orb.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        orb.color,
                        orb.color.withOpacity(0),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: orb.color.withOpacity(0.5),
                        blurRadius: orb.blur,
                        spreadRadius: orb.blur / 2,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
        // Child
        if (widget.child != null) widget.child!,
      ],
    );
  }
}

class _OrbData {
  final Color color;
  final double startX;
  final double startY;
  final double endX;
  final double endY;
  final double size;
  final double blur;

  _OrbData({
    required this.color,
    required this.startX,
    required this.startY,
    required this.endX,
    required this.endY,
    required this.size,
    required this.blur,
  });
}

/// Mesh gradient background
class MeshGradientBackground extends StatefulWidget {
  final Widget? child;
  final List<Color>? colors;
  final bool animate;
  final Duration animationDuration;

  const MeshGradientBackground({
    super.key,
    this.child,
    this.colors,
    this.animate = true,
    this.animationDuration = const Duration(seconds: 10),
  });

  @override
  State<MeshGradientBackground> createState() => _MeshGradientBackgroundState();
}

class _MeshGradientBackgroundState extends State<MeshGradientBackground>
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
    final colors = widget.colors ??
        (isDark
            ? [
                const Color(0xFF0A0A1A),
                AppColors.primary.withOpacity(0.15),
                AppColors.secondary.withOpacity(0.1),
                const Color(0xFF0A0A1A),
              ]
            : [
                const Color(0xFFF5F7FF),
                AppColors.primary.withOpacity(0.08),
                AppColors.secondary.withOpacity(0.05),
                const Color(0xFFF5F7FF),
              ]);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(
                math.sin(_controller.value * math.pi * 2) * 0.5,
                math.cos(_controller.value * math.pi * 2) * 0.5,
              ),
              radius: 1.5 + math.sin(_controller.value * math.pi) * 0.3,
              colors: colors,
              stops: const [0.0, 0.3, 0.6, 1.0],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

/// Static gradient background for performance
class GradientBackground extends StatelessWidget {
  final Widget? child;
  final List<Color>? colors;
  final Alignment begin;
  final Alignment end;

  const GradientBackground({
    super.key,
    this.child,
    this.colors,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveColors = colors ??
        (isDark
            ? [
                AppColors.darkBackground,
                AppColors.darkSurface,
              ]
            : [
                AppColors.lightBackground,
                AppColors.lightSurfaceVariant,
              ]);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: begin,
          end: end,
          colors: effectiveColors,
        ),
      ),
      child: child,
    );
  }
}

/// Subtle particle effect overlay
class ParticleOverlay extends StatefulWidget {
  final Widget? child;
  final int particleCount;
  final Color? particleColor;
  final double maxParticleSize;

  const ParticleOverlay({
    super.key,
    this.child,
    this.particleCount = 30,
    this.particleColor,
    this.maxParticleSize = 3,
  });

  @override
  State<ParticleOverlay> createState() => _ParticleOverlayState();
}

class _ParticleOverlayState extends State<ParticleOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Particle> _particles;
  final _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    _particles = List.generate(widget.particleCount, (_) => _generateParticle());
  }

  _Particle _generateParticle() {
    return _Particle(
      x: _random.nextDouble(),
      y: _random.nextDouble(),
      size: _random.nextDouble() * widget.maxParticleSize + 1,
      speed: 0.0001 + _random.nextDouble() * 0.0003,
      opacity: 0.1 + _random.nextDouble() * 0.3,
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
    final particleColor = widget.particleColor ??
        (isDark ? Colors.white : AppColors.primary);

    return Stack(
      children: [
        if (widget.child != null) widget.child!,
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Update particles
            for (var particle in _particles) {
              particle.y -= particle.speed;
              if (particle.y < 0) {
                particle.y = 1;
                particle.x = _random.nextDouble();
              }
            }

            return CustomPaint(
              size: Size.infinite,
              painter: _ParticlePainter(
                particles: _particles,
                color: particleColor,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _Particle {
  double x;
  double y;
  final double size;
  final double speed;
  final double opacity;

  _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final Color color;

  _ParticlePainter({
    required this.particles,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final paint = Paint()
        ..color = color.withOpacity(particle.opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(particle.x * size.width, particle.y * size.height),
        particle.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
