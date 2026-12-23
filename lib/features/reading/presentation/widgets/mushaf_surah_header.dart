import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_surah.dart';

/// Simple, clean Mushaf-style Surah header
/// Minimalist design without decorations or borders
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
    final surahText = surah.nameArabic;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        surahText,
        style: TextStyle(
          fontFamily: 'UthmanicHafs1',
          fontSize: FurqanType.stat,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white70 : Colors.black87,
          letterSpacing: 1.2,
        ),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Basmala widget for display before surahs (except Surah 9)
class MushafBasmala extends StatelessWidget {
  final bool isDark;
  final double fontSize;

  const MushafBasmala({super.key, required this.isDark, this.fontSize = 24});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: 'UthmanicHafs1',
          fontSize: fontSize,
          color: isDark
              ? FurqanColors.gold
              : const Color(0xFF1A4D2E),
          fontWeight: FontWeight.w600,
          height: 1.6,
        ),
      ),
    );
  }
}
