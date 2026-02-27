import 'package:flutter/material.dart';
import 'package:furqan/core/services/prefs.dart';
import 'dart:math' as math;

enum BgMode { dark, light }

/// Animated background that responds to animation toggle in real-time
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late bool _animationsEnabled;
  late bool _decorationsEnabled;
  late AnimationController _patternController;

  @override
  void initState() {
    super.initState();
    _animationsEnabled = Prefs.animationsNotifier.value;
    _decorationsEnabled = Prefs.decorationsNotifier.value;
    Prefs.animationsNotifier.addListener(_onAnimationToggle);
    Prefs.decorationsNotifier.addListener(_onDecorationsToggle);

    // Pattern rotation controller
    _patternController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 120),
    );

    if (_animationsEnabled && _decorationsEnabled) {
      _patternController.repeat();
    }
  }

  @override
  void dispose() {
    Prefs.animationsNotifier.removeListener(_onAnimationToggle);
    Prefs.decorationsNotifier.removeListener(_onDecorationsToggle);
    _patternController.dispose();
    super.dispose();
  }

  void _onAnimationToggle() {
    if (mounted) {
      setState(() {
        _animationsEnabled = Prefs.animationsNotifier.value;
        if (_animationsEnabled && _decorationsEnabled) {
          _patternController.repeat();
        } else {
          _patternController.stop();
        }
      });
    }
  }

  void _onDecorationsToggle() {
    if (mounted) {
      setState(() {
        _decorationsEnabled = Prefs.decorationsNotifier.value;
        if (_animationsEnabled && _decorationsEnabled) {
          _patternController.repeat();
        } else {
          _patternController.stop();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        // Base animated background
        AnimatedSwitcher(
          key: ValueKey('$isDark-$_animationsEnabled'),
          duration: const Duration(milliseconds: 300),
          child: isDark
              ? _ShootingStars(
                  key: ValueKey(_animationsEnabled),
                  animate: _animationsEnabled,
                )
              : _FloatingParticles(
                  key: ValueKey(_animationsEnabled),
                  animate: _animationsEnabled,
                ),
        ),
        // Islamic pattern overlay (only if decorations enabled)
        if (_decorationsEnabled)
          AnimatedBuilder(
            animation: _patternController,
            builder: (context, child) {
              return Opacity(
                opacity: 0.15,
                child: Transform.rotate(
                  angle: _animationsEnabled
                      ? _patternController.value * 2 * math.pi * 0.02
                      : 0,
                  child: CustomPaint(
                    size: MediaQuery.of(context).size,
                    painter: _IslamicPatternPainter(
                      color: isDark
                          ? const Color(0xFF10B981)
                          : const Color(0xFF047857),
                    ),
                  ),
                ),
              );
            },
          ),
        // Subtle corner decorations (only if decorations enabled)
        if (_decorationsEnabled) _buildCornerDecorations(isDark),
      ],
    );
  }

  Widget _buildCornerDecorations(bool isDark) {
    final color = isDark
        ? const Color(0xFF10B981).withValues(alpha: 0.25)
        : const Color(0xFF047857).withValues(alpha: 0.20);

    return Stack(
      children: [
        // Top-left decoration
        Positioned(
          top: -50,
          left: -50,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 1),
            ),
          ),
        ),
        Positioned(
          top: -30,
          left: -30,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 0.5),
            ),
          ),
        ),
        // Bottom-right decoration
        Positioned(
          bottom: -60,
          right: -60,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 1),
            ),
          ),
        ),
        Positioned(
          bottom: -40,
          right: -40,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 0.5),
            ),
          ),
        ),
        // Top-right small star
        Positioned(
          top: 100,
          right: 30,
          child: Icon(
            Icons.star,
            size: 8,
            color: isDark
                ? const Color(0xFFD4AF37).withValues(alpha: 0.35)
                : const Color(0xFFD4AF37).withValues(alpha: 0.25),
          ),
        ),
        // Bottom-left small star
        Positioned(
          bottom: 150,
          left: 40,
          child: Icon(
            Icons.star,
            size: 6,
            color: isDark
                ? const Color(0xFFD4AF37).withValues(alpha: 0.30)
                : const Color(0xFFD4AF37).withValues(alpha: 0.20),
          ),
        ),
      ],
    );
  }
}

/// Custom painter for subtle Islamic geometric pattern
class _IslamicPatternPainter extends CustomPainter {
  final Color color;

  _IslamicPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    const cellSize = 80.0;
    final cols = (size.width / cellSize).ceil() + 1;
    final rows = (size.height / cellSize).ceil() + 1;

    for (int i = -1; i < cols; i++) {
      for (int j = -1; j < rows; j++) {
        final cx = i * cellSize + cellSize / 2;
        final cy = j * cellSize + cellSize / 2;

        // Draw 8-pointed star pattern
        _drawEightPointStar(canvas, Offset(cx, cy), cellSize * 0.35, paint);
      }
    }
  }

  void _drawEightPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final path = Path();

    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) - math.pi / 2;
      final nextAngle = ((i + 1) * math.pi / 4) - math.pi / 2;

      final outerX = center.dx + radius * math.cos(angle);
      final outerY = center.dy + radius * math.sin(angle);

      final innerRadius = radius * 0.4;
      final midAngle = angle + math.pi / 8;
      final innerX = center.dx + innerRadius * math.cos(midAngle);
      final innerY = center.dy + innerRadius * math.sin(midAngle);

      final nextOuterX = center.dx + radius * math.cos(nextAngle);
      final nextOuterY = center.dy + radius * math.sin(nextAngle);

      if (i == 0) {
        path.moveTo(outerX, outerY);
      }
      path.lineTo(innerX, innerY);
      path.lineTo(nextOuterX, nextOuterY);
    }
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// --- Dark Mode: Shooting Stars ---
class _ShootingStars extends StatefulWidget {
  const _ShootingStars({super.key, required this.animate});
  final bool animate;

  @override
  State<_ShootingStars> createState() => _ShootingStarsState();
}

class _ShootingStarsState extends State<_ShootingStars>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  final List<_Star> _stars = [];
  final math.Random _rng = math.Random();

  @override
  void initState() {
    super.initState();
    // Initialize stars
    for (int i = 0; i < 15; i++) {
      _stars.add(_generateStar());
    }

    if (widget.animate) {
      _startAnimation();
    }
  }

  void _startAnimation() {
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..addListener(() {
            setState(() {
              for (var star in _stars) {
                star.update();
              }
            });
          })
          ..repeat();
  }

  @override
  void didUpdateWidget(_ShootingStars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate != oldWidget.animate) {
      if (widget.animate) {
        _startAnimation();
      } else {
        _controller?.stop();
        _controller?.dispose();
        _controller = null;
      }
    }
  }

  _Star _generateStar() {
    return _Star(
      x: _rng.nextDouble(),
      y: -0.1, // Start slightly above screen
      speed: 0.001 + _rng.nextDouble() * 0.002, // Slower speed
      length: 0.05 + _rng.nextDouble() * 0.08,
      size: 1.0 + _rng.nextDouble() * 1.5,
      opacity: 0.3 + _rng.nextDouble() * 0.7,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          // Slate 950 to Black (Matches React's bg-slate-950)
          colors: [Color(0xFF020617), Color(0xFF0F172A), Colors.black],
        ),
      ),
      child: widget.animate
          ? CustomPaint(painter: _StarPainter(_stars), child: Container())
          : Container(), // No stars when animation is disabled
    );
  }
}

class _Star {
  double x, y, speed, length, size, opacity;
  _Star({
    required this.x,
    required this.y,
    required this.speed,
    required this.length,
    required this.size,
    required this.opacity,
  });

  void update() {
    x -= speed;
    y += speed;
    // Reset if out of bounds (bottom-left)
    if (x < -0.1 || y > 1.1) {
      x = math.Random().nextDouble();
      y = -0.1;
    }
  }
}

class _StarPainter extends CustomPainter {
  final List<_Star> stars;
  _StarPainter(this.stars);

  @override
  void paint(Canvas canvas, Size size) {
    for (var star in stars) {
      final dx = star.x * size.width;
      final dy = star.y * size.height;
      final tailDx = dx + (star.length * size.width);
      final tailDy = dy - (star.length * size.height);

      final paint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: star.opacity),
          ],
        ).createShader(Rect.fromPoints(Offset(tailDx, tailDy), Offset(dx, dy)))
        ..strokeWidth = star.size
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(Offset(tailDx, tailDy), Offset(dx, dy), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// --- Light Mode: Floating Islamic Shapes ---
class _FloatingParticles extends StatefulWidget {
  const _FloatingParticles({super.key, required this.animate});
  final bool animate;

  @override
  State<_FloatingParticles> createState() => _FloatingParticlesState();
}

class _FloatingParticlesState extends State<_FloatingParticles>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  final List<_IslamicShape> _shapes = [];
  final math.Random _rng = math.Random();

  @override
  void initState() {
    super.initState();
    // Mix of crescents and stars
    for (int i = 0; i < 12; i++) {
      _shapes.add(_generateShape(ShapeType.crescent));
    }
    for (int i = 0; i < 8; i++) {
      _shapes.add(_generateShape(ShapeType.star));
    }

    if (widget.animate) {
      _startAnimation();
    }
  }

  void _startAnimation() {
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 30))
          ..addListener(() {
            setState(() {
              for (var shape in _shapes) {
                shape.update();
              }
            });
          })
          ..repeat();
  }

  @override
  void didUpdateWidget(_FloatingParticles oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate != oldWidget.animate) {
      if (widget.animate) {
        _startAnimation();
      } else {
        _controller?.stop();
        _controller?.dispose();
        _controller = null;
      }
    }
  }

  _IslamicShape _generateShape(ShapeType type) {
    return _IslamicShape(
      x: _rng.nextDouble(),
      y: 1.1 + _rng.nextDouble() * 0.3, // Start below screen
      speed: 0.0008 + _rng.nextDouble() * 0.0015,
      size: 8.0 + _rng.nextDouble() * 12.0,
      opacity: 0.15 + _rng.nextDouble() * 0.25,
      wobbleOffset: _rng.nextDouble() * 100,
      rotation: _rng.nextDouble() * math.pi * 2,
      rotationSpeed: (_rng.nextDouble() - 0.5) * 0.02,
      type: type,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9), Colors.white],
        ),
      ),
      child: widget.animate
          ? CustomPaint(
              painter: _IslamicShapePainter(_shapes),
              child: Container(),
            )
          : Container(),
    );
  }
}

enum ShapeType { crescent, star }

class _IslamicShape {
  double x, y, speed, size, opacity, wobbleOffset, rotation, rotationSpeed;
  ShapeType type;

  _IslamicShape({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.opacity,
    required this.wobbleOffset,
    required this.rotation,
    required this.rotationSpeed,
    required this.type,
  });

  void update() {
    y -= speed; // Float up
    x += math.sin(y * 8 + wobbleOffset) * 0.0008; // Gentle sway
    rotation += rotationSpeed; // Gentle rotation

    // Reset when goes off top
    if (y < -0.15) {
      y = 1.15;
      x = math.Random().nextDouble();
    }
  }
}

class _IslamicShapePainter extends CustomPainter {
  final List<_IslamicShape> shapes;
  _IslamicShapePainter(this.shapes);

  @override
  void paint(Canvas canvas, Size size) {
    for (var shape in shapes) {
      final cx = shape.x * size.width;
      final cy = shape.y * size.height;

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(shape.rotation);

      // Golden color for Islamic theme
      final paint = Paint()
        ..color = const Color(0xFFD4AF37).withValues(alpha: shape.opacity)
        ..style = PaintingStyle.fill;

      final strokePaint = Paint()
        ..color = const Color(0xFFB8962D).withValues(alpha: shape.opacity * 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      if (shape.type == ShapeType.crescent) {
        _drawCrescent(canvas, shape.size, paint, strokePaint);
      } else {
        _drawStar(canvas, shape.size, paint, strokePaint);
      }

      canvas.restore();
    }
  }

  void _drawCrescent(
    Canvas canvas,
    double size,
    Paint fillPaint,
    Paint strokePaint,
  ) {
    final path = Path();
    final outerRadius = size;
    final innerRadius = size * 0.7;
    final offset = size * 0.25;

    // Outer arc (right side)
    path.addArc(
      Rect.fromCircle(center: Offset.zero, radius: outerRadius),
      -math.pi / 2,
      math.pi,
    );

    // Inner arc (cut out - left side, offset)
    path.arcTo(
      Rect.fromCircle(center: Offset(offset, 0), radius: innerRadius),
      math.pi / 2,
      -math.pi,
      false,
    );

    path.close();
    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);
  }

  void _drawStar(
    Canvas canvas,
    double size,
    Paint fillPaint,
    Paint strokePaint,
  ) {
    final path = Path();
    const points = 5;
    final outerRadius = size;
    final innerRadius = size * 0.4;

    for (int i = 0; i < points * 2; i++) {
      final angle = (i * math.pi / points) - math.pi / 2;
      final radius = i.isEven ? outerRadius : innerRadius;
      final x = radius * math.cos(angle);
      final y = radius * math.sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
