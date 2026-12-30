import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/themes/emerald_colors.dart';

/// A spiritual card displaying a Quranic verse with decorated Islamic background.
/// Reusable across Ramadan, Seerah, and other Islamic content pages.
class SpiritualVerseCard extends StatelessWidget {
  final bool isDark;
  final bool isArabic;
  final String verseText;
  final String? verseTranslation;
  final String verseReferenceAr;
  final String verseReferenceEn;

  const SpiritualVerseCard({
    super.key,
    required this.isDark,
    required this.isArabic,
    required this.verseText,
    this.verseTranslation,
    required this.verseReferenceAr,
    required this.verseReferenceEn,
  });

  @override
  Widget build(BuildContext context) {
    const goldColor = FurqanColors.gold;
    final goldLight = goldColor.withValues(alpha: 0.15);
    final goldSubtle = goldColor.withValues(alpha: 0.08);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? goldColor.withValues(alpha: 0.25)
              : goldColor.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: goldColor.withValues(alpha: isDark ? 0.08 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          if (!isDark)
            BoxShadow(
              color: EmeraldColors.emerald700.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Stack(
        children: [
          // ─── Decorated background ───
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [
                          const Color(0xFF1A1A2E),
                          const Color(0xFF16213E),
                          const Color(0xFF0F3460).withValues(alpha: 0.6),
                        ]
                      : [
                          const Color(0xFFFFFBF0),
                          Colors.white.withValues(alpha: 0.95),
                          const Color(0xFFFFF8E7),
                        ],
                ),
              ),
            ),
          ),

          // ─── Top-left geometric pattern ───
          Positioned(
            top: -20,
            left: -20,
            child: _GeometricOrnament(
              size: 80,
              color: goldColor.withValues(alpha: isDark ? 0.08 : 0.06),
            ),
          ),

          // ─── Bottom-right geometric pattern ───
          Positioned(
            bottom: -20,
            right: -20,
            child: _GeometricOrnament(
              size: 80,
              color: goldColor.withValues(alpha: isDark ? 0.08 : 0.06),
            ),
          ),

          // ─── Top-right crescent ───
          Positioned(
            top: 10,
            right: 14,
            child: Icon(
              FlutterIslamicIcons.crescentMoon,
              size: 14,
              color: goldColor.withValues(alpha: 0.25),
            ),
          ),

          // ─── Bottom-left crescent ───
          Positioned(
            bottom: 10,
            left: 14,
            child: Icon(
              FlutterIslamicIcons.crescentMoon,
              size: 14,
              color: goldColor.withValues(alpha: 0.25),
            ),
          ),

          // ─── Main content ───
          SingleChildScrollView(
            //  physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top ornament: lanterns row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _OrnamentDot(color: goldSubtle),
                    const SizedBox(width: 6),
                    Container(
                      height: 1,
                      width: 30,
                      color: goldColor.withValues(alpha: 0.2),
                    ),
                    const SizedBox(width: FurqanSpace.sm),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [goldLight, goldSubtle],
                        ),
                        border: Border.all(
                          color: goldColor.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: const Icon(
                        FlutterIslamicIcons.ramadan,
                        size: 20,
                        color: goldColor,
                      ),
                    ),
                    const SizedBox(width: FurqanSpace.sm),
                    Container(
                      height: 1,
                      width: 30,
                      color: goldColor.withValues(alpha: 0.2),
                    ),
                    const SizedBox(width: 6),
                    _OrnamentDot(color: goldSubtle),
                  ],
                ),
                const SizedBox(height: 22),

                // ─── Quranic verse ───
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(
                        color: goldColor.withValues(alpha: 0.4),
                        width: 2,
                      ),
                      left: BorderSide(
                        color: goldColor.withValues(alpha: 0.4),
                        width: 2,
                      ),
                    ),
                  ),
                  child: Text(
                    verseText,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 22,
                      height: 2.0,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : FurqanColors.night,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // ─── Translation ───
                if (!isArabic && verseTranslation != null) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      verseTranslation!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: FurqanType.arabicFamily,
                        fontSize: FurqanType.label,
                        height: 1.5,
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.6)
                            : Colors.black54,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // ─── Ornamental divider ───
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      FlutterIslamicIcons.lantern,
                      size: 11,
                      color: goldColor.withValues(alpha: 0.35),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      height: 1.5,
                      width: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            goldColor.withValues(alpha: 0.0),
                            goldColor.withValues(alpha: 0.6),
                            goldColor.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: FurqanSpace.xs),
                    Icon(
                      FlutterIslamicIcons.crescentMoon,
                      size: 10,
                      color: goldColor.withValues(alpha: 0.5),
                    ),
                    const SizedBox(width: FurqanSpace.xs),
                    Container(
                      height: 1.5,
                      width: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            goldColor.withValues(alpha: 0.0),
                            goldColor.withValues(alpha: 0.6),
                            goldColor.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      FlutterIslamicIcons.lantern,
                      size: 11,
                      color: goldColor.withValues(alpha: 0.35),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // ─── Surah reference badge ───
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? goldColor.withValues(alpha: 0.12)
                        : goldColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(FurqanRadius.md),
                    border: Border.all(
                      color: goldColor.withValues(alpha: 0.2),
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        FlutterIslamicIcons.quran,
                        size: 11,
                        color: goldColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isArabic ? verseReferenceAr : verseReferenceEn,
                        style: const TextStyle(
                          fontFamily: FurqanType.arabicFamily,
                          fontSize: FurqanType.minimum,
                          fontWeight: FontWeight.w600,
                          color: goldColor,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Geometric ornament decoration — Islamic pattern circles.
class _GeometricOrnament extends StatelessWidget {
  final double size;
  final Color color;

  const _GeometricOrnament({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 1.5),
              ),
            ),
          ),
          Positioned(
            top: size * 0.15,
            left: size * 0.15,
            right: size * 0.15,
            bottom: size * 0.15,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 1),
              ),
            ),
          ),
          Center(
            child: Container(
              width: size * 0.3,
              height: size * 0.3,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Simple ornament dot.
class _OrnamentDot extends StatelessWidget {
  final Color color;

  const _OrnamentDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
