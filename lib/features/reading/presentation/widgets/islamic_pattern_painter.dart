import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';

/// Draws the border and corner ornaments for a shared verse.
class IslamicPatternPainter extends CustomPainter {
  final Color primaryColor;
  final double opacity;

  IslamicPatternPainter({
    this.primaryColor = FurqanColors.gold,
    this.opacity = 0.1,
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

  @override
  bool shouldRepaint(IslamicPatternPainter oldDelegate) =>
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.opacity != opacity;
}
