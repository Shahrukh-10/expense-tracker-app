import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Dynamic universe background with stars, planets, asteroids, blackholes, nebulae
class SpaceBackground extends StatefulWidget {
  final Widget child;
  final bool isDark;
  
  const SpaceBackground({
    Key? key,
    required this.child,
    this.isDark = true,
  }) : super(key: key);

  @override
  State<SpaceBackground> createState() => _SpaceBackgroundState();
}

class _SpaceBackgroundState extends State<SpaceBackground> with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _twinkleController;
  
  final List<Star> _stars = [];
  final List<CelestialBody> _celestialBodies = [];
  final List<Asteroid> _asteroids = [];
  final math.Random _random = math.Random();
  
  @override
  void initState() {
    super.initState();
    
    // Main animation for movement - SLOW
    _mainController = AnimationController(
      duration: const Duration(seconds: 60), // Very slow movement
      vsync: this,
    )..repeat();
    
    // Twinkle animation - MUCH SLOWER
    _twinkleController = AnimationController(
      duration: const Duration(seconds: 8), // Slow twinkle (was 3)
      vsync: this,
    )..repeat(reverse: true);
    
    _generateUniverse();
  }
  
  void _generateUniverse() {
    final rand = math.Random(DateTime.now().millisecondsSinceEpoch);
    
    // Generate stars
    _stars.clear();
    for (int i = 0; i < 50; i++) {
      _stars.add(Star(
        x: rand.nextDouble(),
        y: rand.nextDouble(),
        size: rand.nextDouble() * 2 + 0.8,
        twinkleOffset: rand.nextDouble(),
        brightness: rand.nextDouble() * 0.4 + 0.6,
        color: _getStarColor(rand),
      ));
    }
    
    // Generate celestial bodies - GUARANTEED to show some
    _celestialBodies.clear();
    
    // Always add at least one planet
    _celestialBodies.add(CelestialBody(
      type: CelestialType.planet,
      x: 0.7 + rand.nextDouble() * 0.2,
      y: 0.25 + rand.nextDouble() * 0.2,
      size: 12 + rand.nextDouble() * 8,
      speed: 0.08,
      color: const Color(0xFF818CF8),
      hasRing: rand.nextBool(),
    ));
    
    // Add one more random body
    final types = [CelestialType.nebula, CelestialType.comet, CelestialType.planet];
    final type = types[rand.nextInt(types.length)];
    _celestialBodies.add(CelestialBody(
      type: type,
      x: 0.2 + rand.nextDouble() * 0.3,
      y: 0.4 + rand.nextDouble() * 0.3,
      size: type == CelestialType.nebula ? 50.0 : (type == CelestialType.comet ? 3.0 : 10.0),
      speed: type == CelestialType.comet ? 0.3 : 0.05,
      color: type == CelestialType.nebula 
          ? const Color(0xFFF472B6).withOpacity(0.5)
          : (type == CelestialType.comet ? const Color(0xFF60A5FA) : const Color(0xFF34D399)),
      hasRing: false,
    ));
    
    // Sometimes add asteroids
    _asteroids.clear();
    if (rand.nextDouble() > 0.5) {
      for (int i = 0; i < 4; i++) {
        _asteroids.add(Asteroid(
          x: rand.nextDouble(),
          y: rand.nextDouble(),
          size: rand.nextDouble() * 2 + 1,
          speed: rand.nextDouble() * 0.2 + 0.1,
          angle: math.pi / 4,
        ));
      }
    }
  }
  
  Color _getStarColor(math.Random rand) {
    final colors = [
      Colors.white,
      const Color(0xFFFFE4C4),
      const Color(0xFFB0E0E6),
      const Color(0xFFFFF8DC),
    ];
    return colors[rand.nextInt(colors.length)];
  }
  
  @override
  void dispose() {
    _mainController.dispose();
    _twinkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isDark) {
      return widget.child;
    }
    
    return Stack(
      children: [
        // Child content FIRST (background gradient)
        widget.child,
        
        // Space overlay ON TOP
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: Listenable.merge([_mainController, _twinkleController]),
              builder: (context, _) {
                return CustomPaint(
                  painter: UniversePainter(
                    stars: _stars,
                    celestialBodies: _celestialBodies,
                    asteroids: _asteroids,
                    mainValue: _mainController.value,
                    twinkleValue: _twinkleController.value,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

enum CelestialType { planet, nebula, comet }

class Star {
  final double x, y, size, twinkleOffset, brightness;
  final Color color;
  
  Star({
    required this.x,
    required this.y,
    required this.size,
    required this.twinkleOffset,
    required this.brightness,
    required this.color,
  });
}

class CelestialBody {
  final CelestialType type;
  final double x, y, size, speed;
  final Color color;
  final bool hasRing;
  
  CelestialBody({
    required this.type,
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.color,
    this.hasRing = false,
  });
}

class Asteroid {
  final double x, y, size, speed, angle;
  
  Asteroid({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.angle,
  });
}

class UniversePainter extends CustomPainter {
  final List<Star> stars;
  final List<CelestialBody> celestialBodies;
  final List<Asteroid> asteroids;
  final double mainValue;
  final double twinkleValue;
  
  UniversePainter({
    required this.stars,
    required this.celestialBodies,
    required this.asteroids,
    required this.mainValue,
    required this.twinkleValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw nebulae FIRST (background glow)
    for (final body in celestialBodies.where((b) => b.type == CelestialType.nebula)) {
      _drawNebula(canvas, size, body);
    }
    
    // 2. Draw planets
    for (final body in celestialBodies.where((b) => b.type == CelestialType.planet)) {
      _drawPlanet(canvas, size, body);
    }
    
    // 3. Draw stars
    for (final star in stars) {
      _drawStar(canvas, size, star);
    }
    
    // 4. Draw comets
    for (final body in celestialBodies.where((b) => b.type == CelestialType.comet)) {
      _drawComet(canvas, size, body);
    }
    
    // 5. Draw asteroids
    for (final asteroid in asteroids) {
      _drawAsteroid(canvas, size, asteroid);
    }
  }
  
  void _drawStar(Canvas canvas, Size size, Star star) {
    final x = star.x * size.width;
    final y = star.y * size.height;
    
    // SLOWER twinkle calculation
    final twinkle = 0.6 + 0.4 * math.sin((twinkleValue + star.twinkleOffset) * math.pi);
    final opacity = star.brightness * twinkle;
    
    // Glow
    if (star.size > 1.2) {
      final glowPaint = Paint()
        ..color = star.color.withOpacity(opacity * 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(Offset(x, y), star.size * 1.5, glowPaint);
    }
    
    // Core
    final paint = Paint()
      ..color = star.color.withOpacity(opacity)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x, y), star.size, paint);
  }
  
  void _drawPlanet(Canvas canvas, Size size, CelestialBody body) {
    final progress = mainValue * body.speed;
    final x = ((body.x + progress) % 1.3 - 0.15) * size.width;
    final y = body.y * size.height;
    
    // Outer glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          body.color.withOpacity(0.5),
          body.color.withOpacity(0.2),
          body.color.withOpacity(0),
        ],
      ).createShader(Rect.fromCircle(center: Offset(x, y), radius: body.size * 2.5));
    canvas.drawCircle(Offset(x, y), body.size * 2.5, glowPaint);
    
    // Planet body
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: [
          body.color.withOpacity(0.8),
          body.color.withOpacity(0.5),
          body.color.withOpacity(0.3),
        ],
      ).createShader(Rect.fromCircle(center: Offset(x, y), radius: body.size));
    canvas.drawCircle(Offset(x, y), body.size, bodyPaint);
    
    // Ring
    if (body.hasRing) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(0.35);
      final ringPaint = Paint()
        ..color = body.color.withOpacity(0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: body.size * 2.8, height: body.size * 0.6),
        ringPaint,
      );
      canvas.restore();
    }
  }
  
  void _drawNebula(Canvas canvas, Size size, CelestialBody body) {
    final x = body.x * size.width;
    final y = body.y * size.height;
    
    final pulse = 0.85 + 0.15 * math.sin(mainValue * math.pi * 2);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          body.color.withOpacity(0.2 * pulse),
          body.color.withOpacity(0.1 * pulse),
          body.color.withOpacity(0),
        ],
      ).createShader(Rect.fromCircle(center: Offset(x, y), radius: body.size));
    canvas.drawCircle(Offset(x, y), body.size, paint);
  }
  
  void _drawComet(Canvas canvas, Size size, CelestialBody body) {
    final progress = mainValue * body.speed;
    final x = ((body.x + progress) % 1.5 - 0.25) * size.width;
    final y = body.y * size.height;
    
    // Tail
    final tailLength = body.size * 20;
    final tailPath = Path()
      ..moveTo(x, y)
      ..lineTo(x - tailLength, y - tailLength * 0.2);
    
    final tailPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          body.color.withOpacity(0.8),
          body.color.withOpacity(0.3),
          Colors.transparent,
        ],
      ).createShader(Rect.fromPoints(Offset(x, y), Offset(x - tailLength, y)))
      ..strokeWidth = body.size * 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(tailPath, tailPaint);
    
    // Head glow
    final headGlow = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(Offset(x, y), body.size * 1.5, headGlow);
    
    // Head core
    final headPaint = Paint()
      ..color = Colors.white.withOpacity(0.9);
    canvas.drawCircle(Offset(x, y), body.size, headPaint);
  }
  
  void _drawAsteroid(Canvas canvas, Size size, Asteroid asteroid) {
    final progress = mainValue * asteroid.speed;
    final x = ((asteroid.x + progress * math.cos(asteroid.angle)) % 1.2) * size.width;
    final y = ((asteroid.y + progress * math.sin(asteroid.angle) * 0.5) % 1.0) * size.height;
    
    final paint = Paint()
      ..color = const Color(0xFF9CA3AF).withOpacity(0.7)
      ..style = PaintingStyle.fill;
    
    // Simple circle for asteroid
    canvas.drawCircle(Offset(x, y), asteroid.size, paint);
  }

  @override
  bool shouldRepaint(covariant UniversePainter oldDelegate) => true;
}
