import 'package:flutter/material.dart';
import 'dart:math' as math;

/// A spiritual, simple background for Quran reading
/// Features subtle Islamic geometric patterns and a warm, peaceful color scheme
class QuranSpiritualBackground extends StatelessWidget {
  const QuranSpiritualBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  const Color(0xFF0D1B2A), // Deep navy
                  const Color(0xFF1B2838), // Dark blue-grey
                  const Color(0xFF0F1419), // Almost black
                ]
              : [
                  const Color(0xFFFDF8F3), // Warm cream
                  const Color(0xFFF5EDE4), // Light beige
                  const Color(0xFFEDE4D8), // Warm paper
                ],
        ),
      ),
      child: Stack(
        children: [
          // Subtle corner ornaments
          Positioned(
            top: -20,
            right: -20,
            child: _CornerOrnament(isDark: isDark, size: 120),
          ),
          Positioned(
            bottom: -20,
            left: -20,
            child: Transform.rotate(
              angle: math.pi,
              child: _CornerOrnament(isDark: isDark, size: 100),
            ),
          ),
          // Center subtle pattern
          Center(
            child: Opacity(
              opacity: isDark ? 0.03 : 0.04,
              child: CustomPaint(
                size: Size(
                  MediaQuery.of(context).size.width * 0.6,
                  MediaQuery.of(context).size.width * 0.6,
                ),
                painter: _IslamicStarPainter(
                  color: isDark
                      ? const Color(0xFFD4AF37)
                      : const Color(0xFF1A4D2E),
                ),
              ),
            ),
          ),
          // Subtle glow overlay
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.3),
                radius: 1.2,
                colors: isDark
                    ? [
                        const Color(0xFF10B981).withValues(alpha: 0.03),
                        Colors.transparent,
                      ]
                    : [
                        const Color(0xFFD4AF37).withValues(alpha: 0.05),
                        Colors.transparent,
                      ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Corner ornament widget
class _CornerOrnament extends StatelessWidget {
  final bool isDark;
  final double size;

  const _CornerOrnament({required this.isDark, required this.size});

  @override
  Widget build(BuildContext context) {
    final color = isDark
        ? const Color(0xFFD4AF37).withValues(alpha: 0.08)
        : const Color(0xFF1A4D2E).withValues(alpha: 0.06);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Outer arc
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 1),
              ),
            ),
          ),
          // Middle arc
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(size * 0.15),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color.withValues(alpha: color.a * 0.7),
                    width: 0.5,
                  ),
                ),
              ),
            ),
          ),
          // Inner arc
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(size * 0.3),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color.withValues(alpha: color.a * 0.5),
                    width: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Islamic 8-pointed star pattern painter
class _IslamicStarPainter extends CustomPainter {
  final Color color;

  _IslamicStarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw 8-pointed star
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) - math.pi / 2;
      final outerPoint = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final innerAngle = angle + math.pi / 8;
      final innerPoint = Offset(
        center.dx + radius * 0.4 * math.cos(innerAngle),
        center.dy + radius * 0.4 * math.sin(innerAngle),
      );

      if (i == 0) {
        path.moveTo(outerPoint.dx, outerPoint.dy);
      } else {
        path.lineTo(outerPoint.dx, outerPoint.dy);
      }
      path.lineTo(innerPoint.dx, innerPoint.dy);
    }
    path.close();

    canvas.drawPath(path, paint);

    // Draw inner circle
    canvas.drawCircle(center, radius * 0.25, paint);

    // Draw outer circle
    final outerPaint = Paint()
      ..color = color.withValues(alpha: color.a * 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    canvas.drawCircle(center, radius, outerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
