import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Custom painter for the opening Mushaf - Realistic Quran book opening
class MushafPainter extends CustomPainter {
  final double openingProgress;
  final double pagesProgress;
  final Color baseColor;
  final bool isDark;

  MushafPainter({
    required this.openingProgress,
    required this.pagesProgress,
    required this.baseColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Colors
    final coverColor = isDark
        ? const Color(0xFF1A3652) // Deep blue-green for dark
        : const Color(0xFF1B4D3E); // Traditional green for light
    final pageColor = isDark
        ? const Color(0xFFF5F0E1)
        : const Color(0xFFFFFBF0);
    final pageShadow = isDark
        ? const Color(0xFFE8DFD0)
        : const Color(0xFFF0E6D3);
    const goldAccent = FurqanColors.gold;

    // Book dimensions
    const double bookHeight = 120.0;
    const double coverWidth = 75.0;
    const double spineWidth = 12.0;

    // === LAYER 1: Draw shadow beneath the book ===
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15 + (openingProgress * 0.1))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + bookHeight / 2 + 8),
        width: 100 + (openingProgress * 60),
        height: 20 + (openingProgress * 8),
      ),
      shadowPaint,
    );

    // === LAYER 2: Draw the spine (center binding) ===
    final spineGradient =
        LinearGradient(
          colors: [
            coverColor,
            Color.lerp(coverColor, Colors.black, 0.3)!,
            coverColor,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(
          Rect.fromCenter(
            center: center,
            width: spineWidth,
            height: bookHeight,
          ),
        );

    final spinePath = Path();
    final spineTop = center.dy - bookHeight / 2;
    final spineBottom = center.dy + bookHeight / 2;

    // Curved spine shape
    spinePath.moveTo(center.dx - spineWidth / 2, spineTop + 3);
    spinePath.quadraticBezierTo(
      center.dx - spineWidth / 2 - 2,
      center.dy,
      center.dx - spineWidth / 2,
      spineBottom - 3,
    );
    spinePath.lineTo(center.dx + spineWidth / 2, spineBottom - 3);
    spinePath.quadraticBezierTo(
      center.dx + spineWidth / 2 + 2,
      center.dy,
      center.dx + spineWidth / 2,
      spineTop + 3,
    );
    spinePath.close();

    canvas.drawPath(spinePath, Paint()..shader = spineGradient);

    // Spine gold decorative lines
    if (openingProgress > 0.1) {
      final spineDecorPaint = Paint()
        ..color = goldAccent.withValues(alpha: 0.6 * openingProgress)
        ..strokeWidth = 0.8
        ..style = PaintingStyle.stroke;

      canvas.drawLine(
        Offset(center.dx, spineTop + 15),
        Offset(center.dx, spineTop + 25),
        spineDecorPaint,
      );
      canvas.drawLine(
        Offset(center.dx, spineBottom - 15),
        Offset(center.dx, spineBottom - 25),
        spineDecorPaint,
      );
    }

    // === LAYER 3: Draw LEFT page spread (multiple curved pages) ===
    _drawPageSpread(
      canvas: canvas,
      center: center,
      bookHeight: bookHeight,
      coverWidth: coverWidth,
      spineWidth: spineWidth,
      openingProgress: openingProgress,
      pagesProgress: pagesProgress,
      pageColor: pageColor,
      pageShadow: pageShadow,
      isLeft: true,
      isDark: isDark,
    );

    // === LAYER 4: Draw RIGHT page spread ===
    _drawPageSpread(
      canvas: canvas,
      center: center,
      bookHeight: bookHeight,
      coverWidth: coverWidth,
      spineWidth: spineWidth,
      openingProgress: openingProgress,
      pagesProgress: pagesProgress,
      pageColor: pageColor,
      pageShadow: pageShadow,
      isLeft: false,
      isDark: isDark,
    );

    // === LAYER 5: Central glow when opening ===
    if (openingProgress > 0.3) {
      final glowOpacity = ((openingProgress - 0.3) / 0.7) * 0.15;
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            baseColor.withValues(alpha: glowOpacity),
            baseColor.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 60));

      canvas.drawCircle(center, 50, glowPaint);
    }
  }

  void _drawPageSpread({
    required Canvas canvas,
    required Offset center,
    required double bookHeight,
    required double coverWidth,
    required double spineWidth,
    required double openingProgress,
    required double pagesProgress,
    required Color pageColor,
    required Color pageShadow,
    required bool isLeft,
    required bool isDark,
  }) {
    final direction = isLeft ? -1.0 : 1.0;

    // Page dimensions - flat book-like pages
    final pageWidth = coverWidth * (0.35 + (openingProgress * 0.6));

    // Number of visible page layers (stacked pages effect)
    const int pageCount = 4;

    // Draw pages from back to front - FLAT like real Quran pages
    for (int i = pageCount - 1; i >= 0; i--) {
      final pageOffset = i * 1.5; // Stack offset
      final pageOpacity = 1.0 - (i * 0.12);
      final individualWidth = pageWidth - pageOffset;

      // Create FLAT page path (real Mushaf style)
      final pagePath = Path();

      final pageStartX = center.dx + (direction * spineWidth / 2);
      final pageEndX = pageStartX + (direction * individualWidth);
      final pageTop = center.dy - bookHeight / 2 + 8 + pageOffset;
      final pageBottom = center.dy + bookHeight / 2 - 8 - pageOffset;

      // Only slight curve at spine edge (natural page lift)
      final spineCurveDepth = 3.0 * openingProgress;

      // Start at spine top
      pagePath.moveTo(pageStartX, pageTop);

      // Top edge - FLAT, straight line
      pagePath.lineTo(pageEndX, pageTop);

      // Outer edge - STRAIGHT (real book pages are flat)
      pagePath.lineTo(pageEndX, pageBottom);

      // Bottom edge - FLAT, straight line
      pagePath.lineTo(pageStartX, pageBottom);

      // Inner edge (along spine) - very slight natural curve from binding
      pagePath.quadraticBezierTo(
        pageStartX - (direction * spineCurveDepth),
        center.dy,
        pageStartX,
        pageTop,
      );

      pagePath.close();

      // Page gradient - subtle shading for depth
      final pageGradient =
          LinearGradient(
            begin: isLeft ? Alignment.centerRight : Alignment.centerLeft,
            end: isLeft ? Alignment.centerLeft : Alignment.centerRight,
            colors: [
              pageShadow.withValues(
                alpha: pageOpacity * 0.7,
              ), // Shadow near spine
              pageColor.withValues(alpha: pageOpacity),
              pageColor.withValues(alpha: pageOpacity * 0.98),
            ],
            stops: const [0.0, 0.15, 1.0],
          ).createShader(
            Rect.fromLTRB(
              isLeft ? pageEndX : pageStartX,
              pageTop,
              isLeft ? pageStartX : pageEndX,
              pageBottom,
            ),
          );

      canvas.drawPath(pagePath, Paint()..shader = pageGradient);

      // Page edge line (visible page thickness)
      if (i == 0) {
        final edgePaint = Paint()
          ..color = (isDark ? Colors.black38 : Colors.black12)
          ..strokeWidth = 0.5
          ..style = PaintingStyle.stroke;
        canvas.drawPath(pagePath, edgePaint);
      }
    }

    // Draw text lines on the front page (simulating Arabic Quran text)
    if (openingProgress > 0.4 && pagesProgress > 0.2) {
      final textOpacity = ((pagesProgress - 0.2) / 0.8).clamp(0.0, 1.0) * 0.4;

      _drawQuranTextLines(
        canvas: canvas,
        center: center,
        pageWidth: pageWidth,
        bookHeight: bookHeight,
        spineWidth: spineWidth,
        isLeft: isLeft,
        opacity: textOpacity,
        isDark: isDark,
      );
    }

    // No cover - just show the pages opening like a book
  }

  void _drawQuranTextLines({
    required Canvas canvas,
    required Offset center,
    required double pageWidth,
    required double bookHeight,
    required double spineWidth,
    required bool isLeft,
    required double opacity,
    required bool isDark,
  }) {
    final direction = isLeft ? -1.0 : 1.0;
    final textColor = (isDark ? Colors.grey[700]! : Colors.grey[500]!)
        .withValues(alpha: opacity);

    final textPaint = Paint()
      ..color = textColor
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    final startX = center.dx + (direction * (spineWidth / 2 + 10));
    final endX = center.dx + (direction * (spineWidth / 2 + pageWidth - 15));

    // Draw continuous lines that simulate Arabic text
    for (int line = 0; line < 8; line++) {
      final y = center.dy - 40 + (line * 11);

      // Vary line lengths to simulate text paragraphs
      final lineVariation = (line % 3 == 0)
          ? 0.85
          : (line % 3 == 1)
          ? 0.95
          : 0.75;
      final actualEndX =
          startX + (direction * (endX - startX).abs() * lineVariation);

      // Draw single continuous line
      canvas.drawLine(Offset(startX, y), Offset(actualEndX, y), textPaint);
    }

    // Draw a decorative surah header area
    final headerY = center.dy - 50;
    final headerPaint = Paint()
      ..color = textColor.withValues(alpha: opacity * 0.6)
      ..strokeWidth = 0.8;

    // Header box
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset((startX + endX) / 2, headerY),
          width: (endX - startX).abs() * 0.6,
          height: 8,
        ),
        const Radius.circular(2),
      ),
      headerPaint..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant MushafPainter oldDelegate) =>
      openingProgress != oldDelegate.openingProgress ||
      pagesProgress != oldDelegate.pagesProgress;
}

/// Custom painter for subtle Islamic geometric pattern
class IslamicPatternPainter extends CustomPainter {
  final Color color;

  IslamicPatternPainter({required this.color});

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

/// Custom painter for light rays
class LightRaysPainter extends CustomPainter {
  final double progress;
  final double glowIntensity;
  final Color color;

  LightRaysPainter({
    required this.progress,
    required this.glowIntensity,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 40);
    final maxRadius = size.height * 0.8;

    // Draw soft radial rays
    for (int i = 0; i < 12; i++) {
      final angle = (i * math.pi / 6) + (progress * 0.1);
      final rayLength = maxRadius * progress * glowIntensity * 0.8;

      final gradient = RadialGradient(
        center: Alignment.center,
        radius: 0.5,
        colors: [
          color.withValues(alpha: 0.15 * progress),
          color.withValues(alpha: 0.0),
        ],
      );

      final path = Path();
      path.moveTo(center.dx, center.dy);
      path.lineTo(
        center.dx + rayLength * math.cos(angle - 0.05),
        center.dy + rayLength * math.sin(angle - 0.05),
      );
      path.lineTo(
        center.dx + rayLength * math.cos(angle + 0.05),
        center.dy + rayLength * math.sin(angle + 0.05),
      );
      path.close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = gradient.createShader(
            Rect.fromCircle(center: center, radius: rayLength),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant LightRaysPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      glowIntensity != oldDelegate.glowIntensity;
}
