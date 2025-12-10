import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:furqan/features/ai_mode/data/enums/ai_enums.dart';
import '../theme/ai_mode_theme.dart';

class IslamicBackground extends StatelessWidget {
  final LearningMode mode;
  final AnimationController controller;

  const IslamicBackground({
    super.key,
    required this.mode,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base Gradient
        AnimatedContainer(
          duration: const Duration(seconds: 1),
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.5),
              radius: 1.5,
              colors: [
                AiModeTheme.getModeColor(mode).withValues(alpha: 0.15),
                AiModeTheme.bgDark,
              ],
            ),
          ),
        ),
        // Rotating Geometry (Simplified pattern)
        Positioned.fill(
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              return CustomPaint(
                painter: GeometryPainter(
                  color: Colors.white.withValues(alpha: 0.03),
                  rotation: controller.value * 2 * math.pi,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class GeometryPainter extends CustomPainter {
  final Color color;
  final double rotation;

  GeometryPainter({required this.color, required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.8;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    // Draw two interlaced squares (8-point star base)
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: radius, height: radius),
      paint,
    );
    canvas.rotate(math.pi / 4);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: radius, height: radius),
      paint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant GeometryPainter oldDelegate) => true;
}
