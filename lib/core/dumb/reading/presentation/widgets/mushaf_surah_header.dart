import 'package:flutter/material.dart';
import 'package:furqan/core/dumb/reading/domain/entities/mushaf_text_surah.dart';
import 'dart:math' as math;

/// Traditional Mushaf-style Surah header frame
/// Recreated with extreme accuracy to match classic Qur'an manuscript ornamentation
class MushafSurahHeader extends StatelessWidget {
  final MushafTextSurah surah;
  final bool isDark;

  const MushafSurahHeader({
    super.key,
    required this.surah,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final surahText = 'سُورَةُ ${surah.nameArabic}';
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Measure text width to adapt panel size
          final textPainter = TextPainter(
            text: TextSpan(
              text: surahText,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
            textDirection: TextDirection.rtl,
          );
          textPainter.layout();
          
          // Calculate panel width ratio based on text width + padding
          final textWidth = textPainter.width + 40; // Add padding
          final frameWidth = constraints.maxWidth;
          final panelWidthRatio = (textWidth / frameWidth).clamp(0.25, 0.50);
          
          return AspectRatio(
            aspectRatio: 6.0, // Wide aspect ratio matching traditional Mushaf headers
            child: CustomPaint(
              painter: _MushafFramePainter(
                isDark: isDark,
                panelWidthRatio: panelWidthRatio,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    surahText,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFFE8E8E8) : const Color(0xFF1A1A1A),
                      letterSpacing: 2,
                    ),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Highly accurate Mushaf frame painter
/// Replicates traditional Qur'an manuscript ornamentation with:
/// - Dense arabesque patterns on outer edges
/// - Circular medallions near center
/// - Central title panel
/// - Fine intricate linework
/// - Perfect left-right symmetry
class _MushafFramePainter extends CustomPainter {
  final bool isDark;
  final double panelWidthRatio;

  _MushafFramePainter({
    required this.isDark,
    this.panelWidthRatio = 0.32,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final primaryColor = isDark 
        ? const Color(0xFF2A2A2A)  // Dark gray for dark mode
        : const Color(0xFF1A1A1A); // Near black for light mode
    
    final backgroundColor = isDark
        ? const Color(0xFF1E1E1E)
        : const Color(0xFFFAF8F5); // Off-white parchment

    // Fill background
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Draw components in order
    _drawOuterBorder(canvas, size, primaryColor);
    _drawInnerBorder(canvas, size, primaryColor);
    _drawCircularMedallions(canvas, size, primaryColor);
    _drawArabesquePatterns(canvas, size, primaryColor);
    _drawCentralPanel(canvas, size, primaryColor, backgroundColor);
    _drawDecorativeElements(canvas, size, primaryColor);
  }

  /// Draw outer rectangular border with double lines
  void _drawOuterBorder(Canvas canvas, Size size, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Outer border
    canvas.drawRect(
      Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
      paint,
    );

    // Second line (inner of outer border)
    paint.strokeWidth = 0.8;
    canvas.drawRect(
      Rect.fromLTWH(4, 4, size.width - 8, size.height - 8),
      paint,
    );
  }

  /// Draw inner border closer to content
  void _drawInnerBorder(Canvas canvas, Size size, Color color) {
    final paint = Paint()
      ..color = color.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    canvas.drawRect(
      Rect.fromLTWH(8, 8, size.width - 16, size.height - 16),
      paint,
    );
  }

  /// Draw the two circular medallions (left and right of center)
  void _drawCircularMedallions(Canvas canvas, Size size, Color color) {
    final centerY = size.height / 2;
    final medallionRadius = size.height * 0.38;
    
    // Position medallions between outer edge and center
    final leftMedallionX = size.width * 0.22;
    final rightMedallionX = size.width * 0.78;

    _drawMedallion(canvas, Offset(leftMedallionX, centerY), medallionRadius, color);
    _drawMedallion(canvas, Offset(rightMedallionX, centerY), medallionRadius, color);
  }

  /// Draw a single medallion with concentric circles and decorations
  void _drawMedallion(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;

    // Outer circle
    paint.strokeWidth = 1.2;
    canvas.drawCircle(center, radius, paint);

    // Second circle
    paint.strokeWidth = 0.8;
    canvas.drawCircle(center, radius * 0.85, paint);

    // Third circle
    paint.strokeWidth = 0.5;
    canvas.drawCircle(center, radius * 0.7, paint);

    // Inner circle
    paint.strokeWidth = 0.8;
    canvas.drawCircle(center, radius * 0.55, paint);

    // Center filled circle
    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.15, fillPaint);

    // Draw radiating pattern inside medallion
    _drawMedallionPattern(canvas, center, radius, color);
  }

  /// Draw intricate pattern inside medallion
  void _drawMedallionPattern(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..color = color.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.4;

    // 16 radiating lines
    for (int i = 0; i < 16; i++) {
      final angle = i * math.pi / 8;
      final innerR = radius * 0.2;
      final outerR = radius * 0.5;
      
      final start = Offset(
        center.dx + innerR * math.cos(angle),
        center.dy + innerR * math.sin(angle),
      );
      final end = Offset(
        center.dx + outerR * math.cos(angle),
        center.dy + outerR * math.sin(angle),
      );
      canvas.drawLine(start, end, paint);
    }

    // Small decorative arcs between circles
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final arcRadius = radius * 0.12;
      final arcCenter = Offset(
        center.dx + radius * 0.62 * math.cos(angle),
        center.dy + radius * 0.62 * math.sin(angle),
      );
      
      canvas.drawArc(
        Rect.fromCircle(center: arcCenter, radius: arcRadius),
        angle - math.pi / 4,
        math.pi / 2,
        false,
        paint,
      );
    }
  }

  /// Draw dense arabesque patterns on outer edges
  void _drawArabesquePatterns(Canvas canvas, Size size, Color color) {
    // Left side arabesque (from left edge to left medallion)
    _drawArabesqueSide(canvas, size, color, isLeft: true);
    
    // Right side arabesque (from right medallion to right edge)
    _drawArabesqueSide(canvas, size, color, isLeft: false);
  }

  /// Draw arabesque pattern for one side
  void _drawArabesqueSide(Canvas canvas, Size size, Color color, {required bool isLeft}) {
    final startX = isLeft ? 10.0 : size.width * 0.85;
    final endX = isLeft ? size.width * 0.15 : size.width - 10;
    final centerY = size.height / 2;
    final height = size.height - 20;

    // Draw corner flourishes
    _drawCornerFlourish(canvas, Offset(isLeft ? 10 : size.width - 10, 10), color, isLeft, false);
    _drawCornerFlourish(canvas, Offset(isLeft ? 10 : size.width - 10, size.height - 10), color, isLeft, true);

    // Draw vertical vine patterns
    final vines = 3;
    final vineSpacing = (endX - startX).abs() / (vines + 1);
    
    for (int v = 1; v <= vines; v++) {
      final x = isLeft ? startX + vineSpacing * v : endX - vineSpacing * v;
      _drawVerticalVine(canvas, Offset(x, centerY), height * 0.8, color);
    }

    // Draw horizontal connecting elements
    _drawHorizontalBand(canvas, size, startX, endX, centerY - height * 0.35, color);
    _drawHorizontalBand(canvas, size, startX, endX, centerY + height * 0.35, color);

    // Fill with dense leaf patterns
    _drawDenseLeafPattern(canvas, startX, endX, 15.0, size.height - 15, color);
  }

  /// Draw corner flourish decoration
  void _drawCornerFlourish(Canvas canvas, Offset corner, Color color, bool isLeft, bool isBottom) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final xDir = isLeft ? 1.0 : -1.0;
    final yDir = isBottom ? -1.0 : 1.0;
    final flourishSize = 25.0;

    // Main spiral curve
    final path = Path();
    path.moveTo(corner.dx, corner.dy + yDir * 5);
    path.cubicTo(
      corner.dx + xDir * flourishSize * 0.3, corner.dy + yDir * flourishSize * 0.3,
      corner.dx + xDir * flourishSize * 0.5, corner.dy + yDir * flourishSize * 0.1,
      corner.dx + xDir * flourishSize * 0.7, corner.dy + yDir * flourishSize * 0.4,
    );
    canvas.drawPath(path, paint);

    // Secondary curve
    final path2 = Path();
    path2.moveTo(corner.dx + xDir * 5, corner.dy);
    path2.cubicTo(
      corner.dx + xDir * flourishSize * 0.3, corner.dy + yDir * flourishSize * 0.3,
      corner.dx + xDir * flourishSize * 0.1, corner.dy + yDir * flourishSize * 0.5,
      corner.dx + xDir * flourishSize * 0.4, corner.dy + yDir * flourishSize * 0.7,
    );
    canvas.drawPath(path2, paint);

    // Corner diamond
    final diamondPath = Path();
    final dSize = 4.0;
    diamondPath.moveTo(corner.dx + xDir * 8, corner.dy + yDir * 8 - dSize);
    diamondPath.lineTo(corner.dx + xDir * 8 + dSize, corner.dy + yDir * 8);
    diamondPath.lineTo(corner.dx + xDir * 8, corner.dy + yDir * 8 + dSize);
    diamondPath.lineTo(corner.dx + xDir * 8 - dSize, corner.dy + yDir * 8);
    diamondPath.close();
    
    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(diamondPath, fillPaint);
  }

  /// Draw vertical vine/stem pattern
  void _drawVerticalVine(Canvas canvas, Offset center, double height, Color color) {
    final paint = Paint()
      ..color = color.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    // Main vertical line with slight wave
    final path = Path();
    path.moveTo(center.dx, center.dy - height / 2);
    
    final segments = 6;
    final segHeight = height / segments;
    for (int i = 0; i < segments; i++) {
      final y1 = center.dy - height / 2 + i * segHeight + segHeight / 2;
      final x1 = center.dx + (i % 2 == 0 ? 2 : -2);
      final y2 = center.dy - height / 2 + (i + 1) * segHeight;
      path.quadraticBezierTo(x1, y1, center.dx, y2);
    }
    canvas.drawPath(path, paint);

    // Draw small leaves along the vine
    for (int i = 1; i < segments; i++) {
      final y = center.dy - height / 2 + i * segHeight;
      final isLeftLeaf = i % 2 == 0;
      _drawSmallLeaf(canvas, Offset(center.dx, y), isLeftLeaf, color);
    }
  }

  /// Draw a small decorative leaf
  void _drawSmallLeaf(Canvas canvas, Offset point, bool isLeft, Color color) {
    final paint = Paint()
      ..color = color.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.4;

    final xDir = isLeft ? -1.0 : 1.0;
    final leafSize = 6.0;

    final path = Path();
    path.moveTo(point.dx, point.dy);
    path.quadraticBezierTo(
      point.dx + xDir * leafSize,
      point.dy - leafSize * 0.5,
      point.dx + xDir * leafSize * 0.8,
      point.dy - leafSize,
    );
    path.quadraticBezierTo(
      point.dx + xDir * leafSize * 0.3,
      point.dy - leafSize * 0.8,
      point.dx,
      point.dy,
    );
    canvas.drawPath(path, paint);
  }

  /// Draw horizontal decorative band
  void _drawHorizontalBand(Canvas canvas, Size size, double startX, double endX, double y, Color color) {
    final paint = Paint()
      ..color = color.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.4;

    final path = Path();
    path.moveTo(startX, y);
    
    final width = (endX - startX).abs();
    final segments = 8;
    final segWidth = width / segments;
    
    for (int i = 0; i < segments; i++) {
      final x1 = startX < endX 
          ? startX + i * segWidth + segWidth / 2
          : startX - i * segWidth - segWidth / 2;
      final y1 = y + (i % 2 == 0 ? -2 : 2);
      final x2 = startX < endX
          ? startX + (i + 1) * segWidth
          : startX - (i + 1) * segWidth;
      path.quadraticBezierTo(x1, y1, x2, y);
    }
    canvas.drawPath(path, paint);
  }

  /// Draw dense leaf/floral fill pattern
  void _drawDenseLeafPattern(Canvas canvas, double startX, double endX, double startY, double endY, Color color) {
    final paint = Paint()
      ..color = color.withOpacity(0.25)
      ..style = PaintingStyle.fill;

    final random = math.Random(42); // Fixed seed for consistency
    final minX = math.min(startX, endX);
    final maxX = math.max(startX, endX);
    final width = maxX - minX;
    final height = endY - startY;

    // Draw small decorative dots/circles
    for (int i = 0; i < 25; i++) {
      final x = minX + random.nextDouble() * width;
      final y = startY + random.nextDouble() * height;
      final radius = 0.8 + random.nextDouble() * 1.2;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }

    // Draw tiny leaf shapes
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 0.3;
    for (int i = 0; i < 15; i++) {
      final x = minX + random.nextDouble() * width;
      final y = startY + random.nextDouble() * height;
      _drawTinyLeaf(canvas, Offset(x, y), random.nextBool(), color);
    }
  }

  /// Draw tiny decorative leaf
  void _drawTinyLeaf(Canvas canvas, Offset center, bool flip, Color color) {
    final paint = Paint()
      ..color = color.withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.3;

    final leafSize = 3.0;
    final xDir = flip ? -1.0 : 1.0;

    final path = Path();
    path.moveTo(center.dx - xDir * leafSize, center.dy);
    path.quadraticBezierTo(
      center.dx,
      center.dy - leafSize,
      center.dx + xDir * leafSize,
      center.dy,
    );
    path.quadraticBezierTo(
      center.dx,
      center.dy + leafSize * 0.5,
      center.dx - xDir * leafSize,
      center.dy,
    );
    canvas.drawPath(path, paint);
  }

  /// Draw central title panel
  void _drawCentralPanel(Canvas canvas, Size size, Color color, Color bgColor) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final panelWidth = size.width * panelWidthRatio; // Dynamic width based on text
    final panelHeight = size.height * 0.65;

    // Panel background
    final bgPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.fill;

    final panelRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(centerX, centerY), width: panelWidth, height: panelHeight),
      const Radius.circular(2),
    );
    canvas.drawRRect(panelRect, bgPaint);

    // Panel borders
    final borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawRRect(panelRect, borderPaint);

    // Inner border
    borderPaint.strokeWidth = 0.5;
    final innerPanelRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(centerX, centerY), width: panelWidth - 6, height: panelHeight - 6),
      const Radius.circular(1),
    );
    canvas.drawRRect(innerPanelRect, borderPaint);

    // Draw decorative corners on panel
    _drawPanelCorner(canvas, Offset(centerX - panelWidth / 2, centerY - panelHeight / 2), color, false, false);
    _drawPanelCorner(canvas, Offset(centerX + panelWidth / 2, centerY - panelHeight / 2), color, true, false);
    _drawPanelCorner(canvas, Offset(centerX - panelWidth / 2, centerY + panelHeight / 2), color, false, true);
    _drawPanelCorner(canvas, Offset(centerX + panelWidth / 2, centerY + panelHeight / 2), color, true, true);
  }

  /// Draw decorative corner on panel
  void _drawPanelCorner(Canvas canvas, Offset corner, Color color, bool flipX, bool flipY) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;

    final xDir = flipX ? -1.0 : 1.0;
    final yDir = flipY ? -1.0 : 1.0;

    // Small corner flourish
    final path = Path();
    path.moveTo(corner.dx + xDir * 3, corner.dy);
    path.quadraticBezierTo(
      corner.dx + xDir * 1,
      corner.dy + yDir * 1,
      corner.dx,
      corner.dy + yDir * 3,
    );
    canvas.drawPath(path, paint);

    // Tiny diamond
    final dSize = 2.0;
    final dCenter = Offset(corner.dx + xDir * 5, corner.dy + yDir * 5);
    final diamondPath = Path();
    diamondPath.moveTo(dCenter.dx, dCenter.dy - dSize);
    diamondPath.lineTo(dCenter.dx + dSize, dCenter.dy);
    diamondPath.lineTo(dCenter.dx, dCenter.dy + dSize);
    diamondPath.lineTo(dCenter.dx - dSize, dCenter.dy);
    diamondPath.close();
    
    canvas.drawPath(diamondPath, paint);
  }

  /// Draw additional decorative elements
  void _drawDecorativeElements(Canvas canvas, Size size, Color color) {
    final paint = Paint()
      ..color = color.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.4;

    // Draw connecting lines between medallions and center
    final centerY = size.height / 2;
    final leftMedallionEdge = size.width * 0.22 + size.height * 0.38;
    final rightMedallionEdge = size.width * 0.78 - size.height * 0.38;
    // Dynamic panel edges based on panelWidthRatio
    final centerPanelLeft = size.width * (0.5 - panelWidthRatio / 2);
    final centerPanelRight = size.width * (0.5 + panelWidthRatio / 2);

    // Left connector
    canvas.drawLine(
      Offset(leftMedallionEdge + 2, centerY),
      Offset(centerPanelLeft - 2, centerY),
      paint,
    );

    // Right connector
    canvas.drawLine(
      Offset(centerPanelRight + 2, centerY),
      Offset(rightMedallionEdge - 2, centerY),
      paint,
    );

    // Top and bottom decorative lines between center sections
    _drawConnectorDecoration(canvas, leftMedallionEdge, centerPanelLeft, centerY - size.height * 0.25, color);
    _drawConnectorDecoration(canvas, leftMedallionEdge, centerPanelLeft, centerY + size.height * 0.25, color);
    _drawConnectorDecoration(canvas, centerPanelRight, rightMedallionEdge, centerY - size.height * 0.25, color);
    _drawConnectorDecoration(canvas, centerPanelRight, rightMedallionEdge, centerY + size.height * 0.25, color);
  }

  /// Draw connector decoration between sections
  void _drawConnectorDecoration(Canvas canvas, double x1, double x2, double y, Color color) {
    final paint = Paint()
      ..color = color.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.3;

    final centerX = (x1 + x2) / 2;
    
    // Small diamond at center
    final dSize = 2.0;
    final path = Path();
    path.moveTo(centerX, y - dSize);
    path.lineTo(centerX + dSize, y);
    path.lineTo(centerX, y + dSize);
    path.lineTo(centerX - dSize, y);
    path.close();
    canvas.drawPath(path, paint);

    // Lines extending from diamond
    canvas.drawLine(Offset(x1 + 3, y), Offset(centerX - dSize - 2, y), paint);
    canvas.drawLine(Offset(centerX + dSize + 2, y), Offset(x2 - 3, y), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Basmala widget for display before surahs (except Surah 9)
class MushafBasmala extends StatelessWidget {
  final bool isDark;
  final double fontSize;

  const MushafBasmala({
    super.key,
    required this.isDark,
    this.fontSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: fontSize,
          color: isDark ? const Color(0xFFD4AF37) : const Color(0xFF1A4D2E),
          fontWeight: FontWeight.w600,
          height: 1.6,
        ),
      ),
    );
  }
}
