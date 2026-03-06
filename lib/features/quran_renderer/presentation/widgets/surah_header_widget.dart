import 'package:flutter/material.dart';
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';

/// Decorative Surah header that visually matches the Madinah Mushaf style.
///
/// Shows:
///   - Surah Arabic name centred
///   - Juz / Hizb metadata below (optional)
///   - Ornamental border frame
class SurahHeaderWidget extends StatelessWidget {
  final int surahNumber;
  final int? juzNumber;
  final int? hizbNumber;
  final bool isDark;
  final double maxWidth;

  const SurahHeaderWidget({
    super.key,
    required this.surahNumber,
    this.juzNumber,
    this.hizbNumber,
    this.isDark = false,
    this.maxWidth = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    final surahName = getSurahNameArabic(surahNumber);
    final accentColor = isDark
        ? const Color(0xFF10B981)
        : const Color(0xFF065F46);
    final bgColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFF0EDE2);
    final borderColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFD4C9A8);
    final textColor = isDark ? Colors.white : const Color(0xFF1E3A2F);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: maxWidth,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: borderColor.withValues(alpha: 0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Decorative top line ──
            Container(
              width: 60,
              height: 2,
              margin: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(1),
              ),
            ),

            // ── Surah name ──
            Text(
              'سورة $surahName',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: textColor,
                height: 1.3,
              ),
            ),

            // ── Juz / Hizb info ──
            if (juzNumber != null || hizbNumber != null) ...[
              const SizedBox(height: 2),
              Text(
                _buildMeta(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 13,
                  color: accentColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],

            // ── Decorative bottom line ──
            Container(
              width: 60,
              height: 2,
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _buildMeta() {
    final parts = <String>[];
    if (juzNumber != null) parts.add('الجزء $juzNumber');
    if (hizbNumber != null) parts.add('الحزب $hizbNumber');
    return parts.join(' | ');
  }
}
