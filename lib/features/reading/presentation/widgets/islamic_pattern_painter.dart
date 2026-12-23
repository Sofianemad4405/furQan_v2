import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Enhanced Islamic geometric pattern painter with crescent moon and stars
class IslamicPatternPainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;
  final double opacity;
  final bool isArabic;

  IslamicPatternPainter({
    this.primaryColor = const Color(0xFFD4AF37),
    this.secondaryColor = const Color(0xFFFFE4B5),
    this.opacity = 0.1,
    this.isArabic = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = primaryColor.withValues(alpha: opacity * 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Draw decorative border frame
    _drawDecorativeFrame(canvas, size, paint);

    // Draw 4 corner ornaments for a richer feel
    final cornerSize = size.width * 0.14;
    _drawArabesqueCorner(canvas, Offset.zero, cornerSize, paint, topLeft: true);
    _drawArabesqueCorner(
      canvas,
      Offset(size.width, 0),
      cornerSize,
      paint,
      topRight: true,
    );
    _drawArabesqueCorner(
      canvas,
      Offset(0, size.height),
      cornerSize,
      paint,
      bottomLeft: true,
    );
    _drawArabesqueCorner(
      canvas,
      Offset(size.width, size.height),
      cornerSize,
      paint,
      bottomRight: true,
    );

    // Draw subtle center diamond motif
    _drawCenterDiamond(canvas, size, paint);
  }

  void _drawDecorativeFrame(Canvas canvas, Size size, Paint paint) {
    const margin = 8.0;
    final rect = Rect.fromLTWH(
      margin,
      margin,
      size.width - margin * 2,
      size.height - margin * 2,
    );

    // Outer double line frame
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(16)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(4), const Radius.circular(14)),
      paint..strokeWidth = 0.5,
    );
    paint.strokeWidth = 0.8;
  }

  void _drawCenterDiamond(Canvas canvas, Size size, Paint paint) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.06;
    final path = Path()
      ..moveTo(cx, cy - r)
      ..lineTo(cx + r, cy)
      ..lineTo(cx, cy + r)
      ..lineTo(cx - r, cy)
      ..close();
    canvas.drawPath(path, paint);
  }

  // ignore: unused_element
  void _drawEightPointedStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint strokePaint,
    Paint fillPaint,
  ) {
    final path = Path();
    const points = 8;
    const innerRatio = 0.45;

    for (int i = 0; i < points * 2; i++) {
      final angle = (i * math.pi / points) - math.pi / 2;
      final r = i.isEven ? radius : radius * innerRatio;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);

    // Inner star detail
    final innerPath = Path();
    for (int i = 0; i < points * 2; i++) {
      final angle = (i * math.pi / points) - math.pi / 2 + math.pi / 8;
      final r = i.isEven ? radius * 0.5 : radius * 0.25;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);

      if (i == 0) {
        innerPath.moveTo(x, y);
      } else {
        innerPath.lineTo(x, y);
      }
    }
    innerPath.close();
    canvas.drawPath(innerPath, strokePaint);
  }

  // ignore: unused_element
  void _drawCrescentMoon(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, -math.pi / 4, math.pi * 1.5, false, paint);

    final innerRect = Rect.fromCircle(
      center: Offset(center.dx + radius * 0.4, center.dy - radius * 0.1),
      radius: radius * 0.8,
    );

    // Simple line-based crescent
    canvas.drawArc(innerRect, -math.pi / 4, math.pi * 1.5, false, paint);
  }

  // ignore: unused_element
  void _drawGeometricRosette(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(center, radius * 0.6, paint);

    for (int i = 0; i < 6; i++) {
      final angle = i * math.pi / 3;
      final x = center.dx + radius * 0.8 * math.cos(angle);
      final y = center.dy + radius * 0.8 * math.sin(angle);
      canvas.drawCircle(Offset(x, y), radius * 0.2, paint);
    }
  }

  // ignore: unused_element
  void _drawCornerOrnaments(
    Canvas canvas,
    Size size,
    Paint paint,
    Paint fillPaint,
  ) {
    final cornerSize = size.width * 0.18;

    // Top-left
    _drawArabesqueCorner(canvas, Offset.zero, cornerSize, paint, topLeft: true);
    // Top-right
    _drawArabesqueCorner(
      canvas,
      Offset(size.width, 0),
      cornerSize,
      paint,
      topRight: true,
    );
    // Bottom-left
    _drawArabesqueCorner(
      canvas,
      Offset(0, size.height),
      cornerSize,
      paint,
      bottomLeft: true,
    );
    // Bottom-right
    _drawArabesqueCorner(
      canvas,
      Offset(size.width, size.height),
      cornerSize,
      paint,
      bottomRight: true,
    );
  }

  void _drawArabesqueCorner(
    Canvas canvas,
    Offset corner,
    double size,
    Paint paint, {
    bool topLeft = false,
    bool topRight = false,
    bool bottomLeft = false,
    bool bottomRight = false,
  }) {
    final path = Path();

    if (topLeft) {
      path.moveTo(0, size);
      path.cubicTo(size * 0.2, size * 0.8, size * 0.8, size * 0.2, size, 0);
      path.moveTo(0, size * 0.6);
      path.cubicTo(
        size * 0.1,
        size * 0.5,
        size * 0.5,
        size * 0.1,
        size * 0.6,
        0,
      );
      canvas.drawCircle(Offset(size * 0.3, size * 0.3), 1.5, paint);
    } else if (topRight) {
      path.moveTo(corner.dx - size, 0);
      path.cubicTo(
        corner.dx - size * 0.8,
        size * 0.2,
        corner.dx - size * 0.2,
        size * 0.8,
        corner.dx,
        size,
      );
      path.moveTo(corner.dx - size * 0.6, 0);
      path.cubicTo(
        corner.dx - size * 0.5,
        size * 0.1,
        corner.dx - size * 0.1,
        size * 0.5,
        corner.dx,
        size * 0.6,
      );
      canvas.drawCircle(Offset(corner.dx - size * 0.3, size * 0.3), 1.5, paint);
    } else if (bottomLeft) {
      path.moveTo(size, corner.dy);
      path.cubicTo(
        size * 0.8,
        corner.dy - size * 0.2,
        size * 0.2,
        corner.dy - size * 0.8,
        0,
        corner.dy - size,
      );
      path.moveTo(size * 0.6, corner.dy);
      path.cubicTo(
        size * 0.5,
        corner.dy - size * 0.1,
        size * 0.1,
        corner.dy - size * 0.5,
        0,
        corner.dy - size * 0.6,
      );
      canvas.drawCircle(Offset(size * 0.3, corner.dy - size * 0.3), 1.5, paint);
    } else if (bottomRight) {
      path.moveTo(corner.dx, corner.dy - size);
      path.cubicTo(
        corner.dx - size * 0.2,
        corner.dy - size * 0.8,
        corner.dx - size * 0.8,
        corner.dy - size * 0.2,
        corner.dx - size,
        corner.dy,
      );
      path.moveTo(corner.dx, corner.dy - size * 0.6);
      path.cubicTo(
        corner.dx - size * 0.1,
        corner.dy - size * 0.5,
        corner.dx - size * 0.5,
        corner.dy - size * 0.1,
        corner.dx - size * 0.6,
        corner.dy,
      );
      canvas.drawCircle(
        Offset(corner.dx - size * 0.3, corner.dy - size * 0.3),
        1.5,
        paint,
      );
    }

    canvas.drawPath(path, paint);
  }

  // ignore: unused_element
  void _drawSideFloral(
    Canvas canvas,
    Offset center,
    Size size,
    Paint paint,
    Paint fillPaint, {
    required bool isLeft,
  }) {
    final radius = size.width * 0.08;
    final xOffset = isLeft ? radius * 0.5 : -radius * 0.5;

    // Draw lotus-like petals
    for (int i = 0; i < 5; i++) {
      final angle = (i - 2) * math.pi / 8;
      final petalPath = Path();
      final petalX =
          center.dx +
          xOffset +
          (isLeft ? 1 : -1) * radius * 0.3 * math.cos(angle);
      final petalY = center.dy + radius * 0.8 * math.sin(angle);

      petalPath.moveTo(center.dx + xOffset, center.dy);
      petalPath.quadraticBezierTo(
        center.dx + xOffset + (isLeft ? 1 : -1) * radius * 0.5,
        petalY,
        petalX,
        petalY,
      );

      canvas.drawPath(petalPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
