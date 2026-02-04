import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';

/// Generates beautiful custom artwork for audio notifications
/// Creates an Islamic-themed design with surah information
class NotificationArtworkGenerator {
  static const int artworkSize = 512; // Standard notification artwork size
  
  /// Generate and save artwork for Quran surah
  static Future<File?> generateQuranArtwork({
    required int surahNumber,
    required String surahNameArabic,
  }) async {
    try {
      // Create a picture recorder
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      
      // Draw the artwork
      _drawQuranArtwork(
        canvas,
        surahNumber: surahNumber,
        surahNameArabic: surahNameArabic,
      );
      
      // Convert to image
      final picture = recorder.endRecording();
      final image = await picture.toImage(artworkSize, artworkSize);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      
      if (byteData == null) return null;
      
      // Save to cache
      final cacheDir = await getTemporaryDirectory();
      final file = File('${cacheDir.path}/quran_artwork_$surahNumber.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      
      return file;
    } catch (e) {
      debugPrint('❌ Error generating artwork: $e');
      return null;
    }
  }
  
  /// Draw the Quran artwork on canvas
  static void _drawQuranArtwork(
    Canvas canvas, {
    required int surahNumber,
    required String surahNameArabic,
  }) {
    final size = artworkSize.toDouble();
    
    // Background gradient (emerald green to teal)
    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        Offset(size, size),
        [
          const Color(0xFF059669), // Emerald 600
          const Color(0xFF0891B2), // Cyan 600
        ],
      );
    canvas.drawRect(Rect.fromLTWH(0, 0, size, size), bgPaint);
    
    // Add subtle pattern overlay
    _drawIslamicPattern(canvas, size);
    
    // Draw ornamental frame
    _drawOrnamentalFrame(canvas, size);
    
    // Draw surah number in decorative badge
    _drawSurahBadge(canvas, size, surahNumber);
    
    // Draw Arabic surah name
    _drawArabicText(canvas, size, surahNameArabic);
    
    // Draw "القرآن الكريم" (The Holy Quran) at top
    _drawQuranLabel(canvas, size);
  }
  
  /// Draw subtle Islamic geometric pattern
  static void _drawIslamicPattern(Canvas canvas, double size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    // Draw repeating star pattern
    for (double y = 0; y < size; y += 60) {
      for (double x = 0; x < size; x += 60) {
        _drawStar(canvas, Offset(x, y), 15, paint);
      }
    }
  }
  
  /// Draw an 8-pointed star
  static void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = (i * 45) * math.pi / 180;
      final r = i.isEven ? radius : radius * 0.5;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }
  
  /// Draw ornamental border frame
  static void _drawOrnamentalFrame(Canvas canvas, double size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    
    final margin = size * 0.05;
    final rect = Rect.fromLTRB(margin, margin, size - margin, size - margin);
    
    // Outer frame
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(16)),
      paint,
    );
    
    // Inner frame
    final innerMargin = margin + 8;
    final innerRect = Rect.fromLTRB(
      innerMargin,
      innerMargin,
      size - innerMargin,
      size - innerMargin,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, const Radius.circular(12)),
      paint..strokeWidth = 2,
    );
    
    // Corner ornaments
    _drawCornerOrnament(canvas, Offset(margin, margin), paint);
    _drawCornerOrnament(canvas, Offset(size - margin, margin), paint);
    _drawCornerOrnament(canvas, Offset(margin, size - margin), paint);
    _drawCornerOrnament(canvas, Offset(size - margin, size - margin), paint);
  }
  
  /// Draw decorative corner ornament
  static void _drawCornerOrnament(Canvas canvas, Offset corner, Paint paint) {
    final path = Path();
    path.moveTo(corner.dx, corner.dy);
    path.lineTo(corner.dx + 20, corner.dy);
    path.lineTo(corner.dx, corner.dy + 20);
    path.close();
    canvas.drawPath(path, paint..style = PaintingStyle.fill);
  }
  
  /// Draw surah number in a decorative circular badge
  static void _drawSurahBadge(Canvas canvas, double size, int surahNumber) {
    final center = Offset(size / 2, size / 2);
    final radius = size * 0.18;
    
    // Outer glow
    final glowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..maskFilter = const ui.MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(center, radius + 15, glowPaint);
    
    // Badge background
    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15);
    canvas.drawCircle(center, radius, bgPaint);
    
    // Badge border
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius, borderPaint);
    
    // Inner decorative circle
    canvas.drawCircle(center, radius - 10, borderPaint..strokeWidth = 2);
    
    // Draw surah number
    final textPainter = TextPainter(
      text: TextSpan(
        text: surahNumber.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 64,
          fontWeight: FontWeight.bold,
          fontFamily: 'Roboto',
        ),
      ),
      textDirection: TextDirection.ltr,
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
  
  /// Draw Arabic surah name
  static void _drawArabicText(Canvas canvas, double size, String text) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 36,
          fontWeight: FontWeight.bold,
          fontFamily: 'Amiri',
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    textPainter.layout(maxWidth: size * 0.8);
    textPainter.paint(
      canvas,
      Offset(
        (size - textPainter.width) / 2,
        size * 0.72,
      ),
    );
  }
  
  /// Draw "القرآن الكريم" label at top
  static void _drawQuranLabel(Canvas canvas, double size) {
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'القرآن الكريم',
        style: TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.w600,
          fontFamily: 'Amiri',
          letterSpacing: 2,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size - textPainter.width) / 2,
        size * 0.15,
      ),
    );
  }
}
