import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:furqan/core/dumb/reading/domain/entities/surah.dart';
import 'package:furqan/core/dumb/reading/domain/entities/verse.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Islamic geometric pattern painter for background decoration
class IslamicPatternPainter extends CustomPainter {
  final Color color;
  final double opacity;

  IslamicPatternPainter({
    this.color = const Color(0xFFD4AF37),
    this.opacity = 0.08,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final fillPaint = Paint()
      ..color = color.withOpacity(opacity * 0.3)
      ..style = PaintingStyle.fill;

    // Draw 8-pointed stars (Islamic pattern)
    _drawEightPointedStar(
      canvas,
      Offset(size.width * 0.1, size.height * 0.15),
      25,
      paint,
      fillPaint,
    );
    _drawEightPointedStar(
      canvas,
      Offset(size.width * 0.9, size.height * 0.1),
      30,
      paint,
      fillPaint,
    );
    _drawEightPointedStar(
      canvas,
      Offset(size.width * 0.85, size.height * 0.85),
      35,
      paint,
      fillPaint,
    );
    _drawEightPointedStar(
      canvas,
      Offset(size.width * 0.15, size.height * 0.9),
      28,
      paint,
      fillPaint,
    );
    _drawEightPointedStar(
      canvas,
      Offset(size.width * 0.5, size.height * 0.05),
      20,
      paint,
      fillPaint,
    );
    _drawEightPointedStar(
      canvas,
      Offset(size.width * 0.5, size.height * 0.95),
      22,
      paint,
      fillPaint,
    );

    // Draw circular geometric patterns
    _drawGeometricCircle(
      canvas,
      Offset(size.width * 0.05, size.height * 0.5),
      40,
      paint,
    );
    _drawGeometricCircle(
      canvas,
      Offset(size.width * 0.95, size.height * 0.5),
      45,
      paint,
    );

    // Draw corner arabesque curves
    _drawCornerArabesque(canvas, size, paint);
  }

  void _drawEightPointedStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint strokePaint,
    Paint fillPaint,
  ) {
    final path = Path();
    const points = 8;
    const innerRatio = 0.5;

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
  }

  void _drawGeometricCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    // Outer circle
    canvas.drawCircle(center, radius, paint);
    // Inner decorative circles
    canvas.drawCircle(center, radius * 0.7, paint);
    canvas.drawCircle(center, radius * 0.4, paint);

    // Cross lines
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final startX = center.dx + radius * 0.3 * math.cos(angle);
      final startY = center.dy + radius * 0.3 * math.sin(angle);
      final endX = center.dx + radius * math.cos(angle);
      final endY = center.dy + radius * math.sin(angle);
      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
    }
  }

  void _drawCornerArabesque(Canvas canvas, Size size, Paint paint) {
    // Top-left corner curve
    final topLeftPath = Path()
      ..moveTo(0, 40)
      ..quadraticBezierTo(20, 20, 40, 0);
    canvas.drawPath(topLeftPath, paint);

    // Top-right corner curve
    final topRightPath = Path()
      ..moveTo(size.width - 40, 0)
      ..quadraticBezierTo(size.width - 20, 20, size.width, 40);
    canvas.drawPath(topRightPath, paint);

    // Bottom-left corner curve
    final bottomLeftPath = Path()
      ..moveTo(0, size.height - 40)
      ..quadraticBezierTo(20, size.height - 20, 40, size.height);
    canvas.drawPath(bottomLeftPath, paint);

    // Bottom-right corner curve
    final bottomRightPath = Path()
      ..moveTo(size.width - 40, size.height)
      ..quadraticBezierTo(
        size.width - 20,
        size.height - 20,
        size.width,
        size.height - 40,
      );
    canvas.drawPath(bottomRightPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A beautifully designed Islamic verse card that can be shared as an image
class ShareableVerseCard extends StatelessWidget {
  final Verse verse;
  final Surah surah;
  final int displayVerseNumber;
  final bool isBasmala;
  final GlobalKey repaintBoundaryKey;

  const ShareableVerseCard({
    super.key,
    required this.verse,
    required this.surah,
    required this.displayVerseNumber,
    required this.repaintBoundaryKey,
    this.isBasmala = false,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: repaintBoundaryKey,
      child: Container(
        width: 340,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A2E2E), // Dark teal
              Color(0xFF0F3D3E), // Deep teal
              Color(0xFF134E4E), // Medium teal
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFD4AF37).withOpacity(0.4),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Islamic pattern background
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: CustomPaint(
                  painter: IslamicPatternPainter(
                    color: const Color(0xFFD4AF37),
                    opacity: 0.06,
                  ),
                ),
              ),
            ),
            // Main content
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top ornament
                _buildOrnament(),
                const SizedBox(height: 12),

                // Unified content block
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFD4AF37).withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Surah name with verse number - compact header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Gold star
                          const Icon(
                            Icons.auto_awesome,
                            color: Color(0xFFD4AF37),
                            size: 12,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isBasmala
                                ? 'بِسْمِ اللَّهِ'
                                : 'سورة ${surah.name} • آية ${_toArabicNumber(displayVerseNumber)}',
                            style: const TextStyle(
                              color: Color(0xFFD4AF37),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Amiri',
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.auto_awesome,
                            color: Color(0xFFD4AF37),
                            size: 12,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Arabic verse text
                      Text(
                        verse.text,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontFamily: 'Amiri',
                          height: 1.7,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      // Translation (if available)
                      if (verse.translation.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            verse.translation,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 12,
                              height: 1.5,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                // Bottom ornament
                _buildOrnament(),

                const SizedBox(height: 10),
                // App branding - subtle
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'FurQan',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrnament() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFFD4AF37).withOpacity(0.6),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFD4AF37).withOpacity(0.6),
                width: 1,
              ),
            ),
            child: Center(
              child: Container(
                width: 3,
                height: 3,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFD4AF37),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFD4AF37).withOpacity(0.6),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _toArabicNumber(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((digit) {
      final index = int.tryParse(digit);
      return index != null ? arabicDigits[index] : digit;
    }).join();
  }
}

/// Utility class to capture and share verse cards
class VerseShareUtils {
  /// Captures the widget and shares it as an image
  static Future<void> shareVerse({
    required GlobalKey repaintBoundaryKey,
    required Surah surah,
    required int verseNumber,
    required bool isBasmala,
  }) async {
    try {
      final boundary =
          repaintBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception('Could not capture verse card');
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        throw Exception('Could not convert image to bytes');
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      final tempDir = await getTemporaryDirectory();
      final fileName =
          'verse_${surah.index}_${verseNumber}_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(pngBytes);

      final shareText = isBasmala
          ? 'Basmala from Surah ${surah.name}'
          : 'Verse $verseNumber from Surah ${surah.name}';

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: shareText,
          subject: 'Quran Verse - FurQan App',
        ),
      );
    } catch (e) {
      rethrow;
    }
  }
}
