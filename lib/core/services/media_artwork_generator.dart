import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

/// Generates spiritual artwork for media session notifications
/// Creates a calm, respectful visual for Quran audio playback
class MediaArtworkGenerator {
  static const int artworkSize = 512;

  /// Generate artwork for a specific surah
  /// Returns a file URI that can be used with MediaItem.artUri
  static Future<Uri?> generateSurahArtwork({
    required int surahNumber,
    String? surahNameArabic,
  }) async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final size = Size(artworkSize.toDouble(), artworkSize.toDouble());

      // Draw the spiritual background
      _drawSpiritualBackground(canvas, size);

      // Draw decorative Islamic pattern
      _drawIslamicPattern(canvas, size);

      // Draw central medallion with surah number
      _drawCentralMedallion(canvas, size, surahNumber);

      // Draw headphones icon subtly
      _drawHeadphonesIcon(canvas, size);

      // Draw surah number prominently
      _drawSurahNumber(canvas, size, surahNumber);

      // Draw app branding
      _drawBranding(canvas, size);

      // Convert to image
      final picture = recorder.endRecording();
      final image = await picture.toImage(artworkSize, artworkSize);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) return null;

      // Save to temporary file
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/surah_artwork_$surahNumber.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      return file.uri;
    } catch (e) {
      debugPrint('Error generating artwork: $e');
      return null;
    }
  }

  /// Generate default artwork when no specific surah is playing
  static Future<Uri?> generateDefaultArtwork() async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final size = Size(artworkSize.toDouble(), artworkSize.toDouble());

      _drawSpiritualBackground(canvas, size);
      _drawIslamicPattern(canvas, size);
      _drawDefaultCenterDesign(canvas, size);
      _drawHeadphonesIcon(canvas, size);
      _drawBranding(canvas, size);

      final picture = recorder.endRecording();
      final image = await picture.toImage(artworkSize, artworkSize);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) return null;

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/quran_default_artwork.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      return file.uri;
    } catch (e) {
      debugPrint('Error generating default artwork: $e');
      return null;
    }
  }

  /// Draw spiritual gradient background
  static void _drawSpiritualBackground(Canvas canvas, Size size) {
    // Deep spiritual gradient - emerald to dark teal
    final gradient = ui.Gradient.radial(
      Offset(size.width / 2, size.height * 0.3),
      size.width * 0.8,
      [
        const Color(0xFF0D4D40), // Deep teal
        const Color(0xFF064E3B), // Emerald dark
        const Color(0xFF022C22), // Almost black green
      ],
      [0.0, 0.5, 1.0],
    );

    final paint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // Add subtle texture overlay
    final texturePaint = Paint()
      ..color = const Color(0xFFD4AF37).withOpacity(0.02)
      ..style = PaintingStyle.fill;

    // Draw subtle noise pattern
    final random = math.Random(42);
    for (int i = 0; i < 200; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 2 + 0.5;
      canvas.drawCircle(Offset(x, y), radius, texturePaint);
    }
  }

  /// Draw subtle Islamic geometric pattern
  static void _drawIslamicPattern(Canvas canvas, Size size) {
    final patternPaint = Paint()
      ..color = const Color(0xFFD4AF37).withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final center = Offset(size.width / 2, size.height / 2);

    // Draw concentric 8-pointed stars
    for (int ring = 1; ring <= 3; ring++) {
      final radius = size.width * 0.15 * ring;
      _draw8PointedStar(canvas, center, radius, patternPaint);
    }

    // Draw corner arabesques
    final cornerPaint = Paint()
      ..color = const Color(0xFFD4AF37).withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    _drawCornerArabesque(
      canvas,
      const Offset(0, 0),
      size.width * 0.25,
      cornerPaint,
      false,
      false,
    );
    _drawCornerArabesque(
      canvas,
      Offset(size.width, 0),
      size.width * 0.25,
      cornerPaint,
      true,
      false,
    );
    _drawCornerArabesque(
      canvas,
      Offset(0, size.height),
      size.width * 0.25,
      cornerPaint,
      false,
      true,
    );
    _drawCornerArabesque(
      canvas,
      Offset(size.width, size.height),
      size.width * 0.25,
      cornerPaint,
      true,
      true,
    );
  }

  /// Draw 8-pointed star pattern
  static void _draw8PointedStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final path = Path();

    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) - math.pi / 2;
      final outerPoint = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final innerAngle = angle + math.pi / 8;
      final innerPoint = Offset(
        center.dx + radius * 0.5 * math.cos(innerAngle),
        center.dy + radius * 0.5 * math.sin(innerAngle),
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
  }

  /// Draw corner arabesque pattern
  static void _drawCornerArabesque(
    Canvas canvas,
    Offset corner,
    double size,
    Paint paint,
    bool flipX,
    bool flipY,
  ) {
    final xDir = flipX ? -1.0 : 1.0;
    final yDir = flipY ? -1.0 : 1.0;

    // Main curve
    final path = Path();
    path.moveTo(corner.dx, corner.dy + yDir * size);
    path.quadraticBezierTo(
      corner.dx + xDir * size * 0.3,
      corner.dy + yDir * size * 0.3,
      corner.dx + xDir * size,
      corner.dy,
    );

    canvas.drawPath(path, paint);

    // Secondary flourish
    final flourishPath = Path();
    flourishPath.moveTo(
      corner.dx + xDir * size * 0.2,
      corner.dy + yDir * size * 0.5,
    );
    flourishPath.quadraticBezierTo(
      corner.dx + xDir * size * 0.4,
      corner.dy + yDir * size * 0.4,
      corner.dx + xDir * size * 0.5,
      corner.dy + yDir * size * 0.2,
    );

    canvas.drawPath(flourishPath, paint..strokeWidth = 1.0);
  }

  /// Draw central medallion
  static void _drawCentralMedallion(Canvas canvas, Size size, int surahNumber) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.28;

    // Outer glow
    final glowPaint = Paint()
      ..color = const Color(0xFFD4AF37).withOpacity(0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    canvas.drawCircle(center, radius + 10, glowPaint);

    // Main circle border
    final borderPaint = Paint()
      ..color = const Color(0xFFD4AF37).withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(center, radius, borderPaint);

    // Inner circle
    final innerPaint = Paint()
      ..color = const Color(0xFFD4AF37).withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(center, radius * 0.85, innerPaint);

    // Decorative inner ring
    canvas.drawCircle(center, radius * 0.7, innerPaint..strokeWidth = 1);
  }

  /// Draw surah number in the center
  static void _drawSurahNumber(Canvas canvas, Size size, int surahNumber) {
    final center = Offset(size.width / 2, size.height / 2);

    // Convert to Arabic numerals
    final arabicNumber = _toArabicNumerals(surahNumber);

    final textPainter = TextPainter(
      text: TextSpan(
        text: arabicNumber,
        style: TextStyle(
          color: const Color(0xFFD4AF37),
          fontSize: size.width * 0.18,
          fontWeight: FontWeight.bold,
          fontFamily: 'Amiri',
        ),
      ),
      textDirection: TextDirection.rtl,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  /// Draw subtle headphones icon
  static void _drawHeadphonesIcon(Canvas canvas, Size size) {
    final iconPaint = Paint()
      ..color = const Color(0xFFD4AF37).withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height * 0.82);
    final iconSize = size.width * 0.08;

    // Headband arc
    final headbandPath = Path();
    headbandPath.addArc(
      Rect.fromCenter(
        center: center,
        width: iconSize * 2,
        height: iconSize * 1.5,
      ),
      math.pi,
      math.pi,
    );
    canvas.drawPath(headbandPath, iconPaint);

    // Left earpiece
    final leftEar = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx - iconSize, center.dy + iconSize * 0.3),
        width: iconSize * 0.5,
        height: iconSize * 0.8,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(leftEar, iconPaint);

    // Right earpiece
    final rightEar = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx + iconSize, center.dy + iconSize * 0.3),
        width: iconSize * 0.5,
        height: iconSize * 0.8,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(rightEar, iconPaint);
  }

  /// Draw app branding at top
  static void _drawBranding(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'الفُرقان',
        style: TextStyle(
          color: const Color(0xFFD4AF37).withOpacity(0.5),
          fontSize: size.width * 0.06,
          fontWeight: FontWeight.w500,
          fontFamily: 'Amiri',
        ),
      ),
      textDirection: TextDirection.rtl,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(size.width / 2 - textPainter.width / 2, size.height * 0.12),
    );
  }

  /// Draw default center design (when no surah specified)
  static void _drawDefaultCenterDesign(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Draw Quran icon representation
    final bookPaint = Paint()
      ..color = const Color(0xFFD4AF37).withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final bookWidth = size.width * 0.25;
    final bookHeight = size.width * 0.3;

    // Book outline
    final bookPath = Path();
    bookPath.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: bookWidth, height: bookHeight),
        const Radius.circular(4),
      ),
    );
    canvas.drawPath(bookPath, bookPaint);

    // Book spine
    canvas.drawLine(
      Offset(center.dx, center.dy - bookHeight / 2),
      Offset(center.dx, center.dy + bookHeight / 2),
      bookPaint..strokeWidth = 1.5,
    );

    // Decorative lines (pages)
    for (int i = 1; i <= 3; i++) {
      final offset = bookWidth * 0.1 * i;
      canvas.drawLine(
        Offset(
          center.dx - bookWidth / 4 + offset / 2,
          center.dy - bookHeight / 3,
        ),
        Offset(
          center.dx - bookWidth / 4 + offset / 2,
          center.dy + bookHeight / 3,
        ),
        bookPaint..strokeWidth = 0.5,
      );
    }
  }

  /// Convert number to Arabic numerals
  static String _toArabicNumerals(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((digit) {
      final index = int.tryParse(digit);
      return index != null ? arabicDigits[index] : digit;
    }).join();
  }
}
