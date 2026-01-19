import 'package:flutter/material.dart';
import 'package:furqan/core/dumb/reading/domain/entities/mushaf_text_surah.dart';

/// Decorative Surah header inspired by traditional Mushaf design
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
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: CustomPaint(
        painter: _SurahHeaderPainter(isDark: isDark),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Surah name in Arabic with decorative styling
              Text(
                surah.nameArabic,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isDark ? const Color(0xFFD4AF37) : const Color(0xFF1A4D2E),
                  letterSpacing: 2,
                ),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 4),
              // Ayah count indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildDecorator(),
                  const SizedBox(width: 8),
                  Text(
                    '${_toArabicNumber(surah.totalAyahs)} آيات',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 14,
                      color: isDark 
                          ? Colors.grey[400] 
                          : Colors.grey[600],
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(width: 8),
                  _buildDecorator(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDecorator() {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? const Color(0xFFD4AF37) : const Color(0xFF1A4D2E),
      ),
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

/// Custom painter for the decorative frame
class _SurahHeaderPainter extends CustomPainter {
  final bool isDark;

  _SurahHeaderPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final primaryColor = isDark 
        ? const Color(0xFFD4AF37).withValues(alpha: 0.8)
        : const Color(0xFF1A4D2E).withValues(alpha: 0.8);
    
    final fillColor = isDark
        ? const Color(0xFF1A2E1A).withValues(alpha: 0.6)
        : const Color(0xFFF5F5DC).withValues(alpha: 0.8);

    final paint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    // Draw outer decorative frame
    final outerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(16),
    );
    
    // Fill background
    canvas.drawRRect(outerRect, fillPaint);
    
    // Draw border
    canvas.drawRRect(outerRect, paint);

    // Draw inner decorative line
    final innerPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final innerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(4, 4, size.width - 8, size.height - 8),
      const Radius.circular(12),
    );
    canvas.drawRRect(innerRect, innerPaint);

    // Draw corner ornaments
    _drawCornerOrnament(canvas, const Offset(8, 8), primaryColor);
    _drawCornerOrnament(canvas, Offset(size.width - 8, 8), primaryColor);
    _drawCornerOrnament(canvas, Offset(8, size.height - 8), primaryColor);
    _drawCornerOrnament(canvas, Offset(size.width - 8, size.height - 8), primaryColor);

    // Draw decorative elements on sides
    _drawSideDecoration(canvas, Offset(size.width / 2, 0), primaryColor);
    _drawSideDecoration(canvas, Offset(size.width / 2, size.height), primaryColor);
  }

  void _drawCornerOrnament(Canvas canvas, Offset center, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Small diamond shape
    final path = Path();
    path.moveTo(center.dx, center.dy - 4);
    path.lineTo(center.dx + 4, center.dy);
    path.lineTo(center.dx, center.dy + 4);
    path.lineTo(center.dx - 4, center.dy);
    path.close();

    canvas.drawPath(path, paint);
  }

  void _drawSideDecoration(Canvas canvas, Offset center, Color color) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    // Draw small ornamental dots
    for (int i = -2; i <= 2; i++) {
      if (i == 0) continue;
      canvas.drawCircle(
        Offset(center.dx + i * 15, center.dy),
        2,
        paint,
      );
    }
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
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: fontSize,
          color: isDark ? const Color(0xFFD4AF37) : const Color(0xFF1A4D2E),
          fontWeight: FontWeight.w600,
          height: 1.8,
        ),
      ),
    );
  }
}
