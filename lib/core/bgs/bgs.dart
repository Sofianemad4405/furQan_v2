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

class _AnimatedBackgroundState extends State<AnimatedBackground> {
  late bool _animationsEnabled;

  @override
  void initState() {
    super.initState();
    _animationsEnabled = Prefs.animationsNotifier.value;
    Prefs.animationsNotifier.addListener(_onAnimationToggle);
  }

  @override
  void dispose() {
    Prefs.animationsNotifier.removeListener(_onAnimationToggle);
    super.dispose();
  }

  void _onAnimationToggle() {
    if (mounted) {
      setState(() {
        _animationsEnabled = Prefs.animationsNotifier.value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedSwitcher(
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
    );
  }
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
      speed: 0.005 + _rng.nextDouble() * 0.005,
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

// --- Light Mode: Floating Particles ---
class _FloatingParticles extends StatefulWidget {
  const _FloatingParticles({super.key, required this.animate});
  final bool animate;

  @override
  State<_FloatingParticles> createState() => _FloatingParticlesState();
}

class _FloatingParticlesState extends State<_FloatingParticles>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  final List<_Particle> _particles = [];
  final math.Random _rng = math.Random();

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 25; i++) {
      _particles.add(_generateParticle());
    }

    if (widget.animate) {
      _startAnimation();
    }
  }

  void _startAnimation() {
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 20))
          ..addListener(() {
            setState(() {
              for (var p in _particles) {
                p.update();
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

  _Particle _generateParticle() {
    return _Particle(
      x: _rng.nextDouble(),
      y: 1.1, // Start below screen
      speed: 0.001 + _rng.nextDouble() * 0.002,
      size: 2.0 + _rng.nextDouble() * 6.0,
      opacity: 0.1 + _rng.nextDouble() * 0.3,
      wobbleOffset: _rng.nextDouble() * 100,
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
          // Sky 50 to White (Matches React's bg-slate-50)
          colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9), Colors.white],
        ),
      ),
      child: widget.animate
          ? CustomPaint(
              painter: _ParticlePainter(_particles),
              child: Container(),
            )
          : Container(), // No particles when animation is disabled
    );
  }
}

class _Particle {
  double x, y, speed, size, opacity, wobbleOffset;
  _Particle({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.opacity,
    required this.wobbleOffset,
  });

  void update() {
    y -= speed; // Float up
    x += math.sin(y * 10 + wobbleOffset) * 0.001; // Gentle sway
    if (y < -0.1) {
      y = 1.1;
      x = math.Random().nextDouble();
    }
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  _ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (var p in particles) {
      final paint = Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: p.opacity)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(p.x * size.width, p.y * size.height),
        p.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
