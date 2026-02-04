import 'package:flutter/material.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_surah.dart';

/// Simple, elegant Mushaf-style Surah header
/// Clean minimalist design with subtle decorations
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
    final primaryColor = isDark 
        ? const Color(0xFF10B981)  // Emerald for dark mode
        : const Color(0xFF059669); // Darker emerald for light mode
    final bgColor = isDark
        ? const Color(0xFF0F172A).withValues(alpha: 0.6)
        : Colors.white.withValues(alpha: 0.8);
    final borderColor = isDark
        ? primaryColor.withValues(alpha: 0.3)
        : primaryColor.withValues(alpha: 0.2);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Left decorative element
            _buildDecorativeElement(primaryColor),
            const SizedBox(width: 16),
            
            // Surah name
            Flexible(
              child: Text(
                surahText,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                  letterSpacing: 1.5,
                ),
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
              ),
            ),
            
            const SizedBox(width: 16),
            // Right decorative element
            _buildDecorativeElement(primaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildDecorativeElement(Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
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
