import 'dart:io';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:furqan/core/utils/localization_utils.dart';
import 'islamic_pattern_painter.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/features/reading/domain/entities/surah.dart';
import 'package:furqan/features/reading/domain/entities/verse.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// A beautifully designed Islamic verse card with locale-aware styling
/// Enhanced with distinct Light and Dark mode variants featuring Islamic design
class ShareableVerseCard extends StatelessWidget {
  final Verse verse;
  final Surah surah;
  final int displayVerseNumber;
  final bool isBasmala;
  final GlobalKey repaintBoundaryKey;
  final bool isArabic;
  final bool isDarkMode;
  final String? surahNameArabic; // Optional Arabic name from metadata

  const ShareableVerseCard({
    super.key,
    required this.verse,
    required this.surah,
    required this.displayVerseNumber,
    required this.repaintBoundaryKey,
    this.isBasmala = false,
    this.isArabic = true,
    this.isDarkMode = true,
    this.surahNameArabic,
  });

  // Islamic color palette
  static const Color _goldAccent = Color(0xFFD4AF37);
  static const Color _lightGold = Color(0xFFE8D5B7);

  // Light mode colors
  static const Color _lightBg3 = Color(0xFFE8DFD3);
  static const Color _lightTextPrimary = Color(0xFF1A2E1A);
  static const Color _lightTextSecondary = Color(0xFF3D5A3D);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: repaintBoundaryKey,
      child: isDarkMode ? _buildDarkModeCard() : _buildLightModeCard(),
    );
  }

  /// Dark Mode Card - Deep forest green with golden accents
  Widget _buildDarkModeCard() {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFD4AF37),
            Color(0xFFB8962D),
            Color(0xFFD4AF37),
            Color(0xFFB8962D),
            Color(0xFFD4AF37),
          ],
          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _goldAccent.withValues(alpha: 0.35),
            blurRadius: 24,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: const Color(0xFF0A1F1C).withValues(alpha: 0.5),
            blurRadius: 40,
            spreadRadius: -5,
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF081A16),
              Color(0xFF0D2818),
              Color(0xFF163D28),
              Color(0xFF0D2818),
              Color(0xFF081A16),
            ],
            stops: [0.0, 0.25, 0.5, 0.75, 1.0],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            // Islamic pattern background
            Positioned.fill(
              child: CustomPaint(
                painter: IslamicPatternPainter(
                  primaryColor: _goldAccent,
                  opacity: 0.1,
                  isArabic: isArabic,
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Decorative header with crescent and mosque
                _buildDarkHeader(),
                const SizedBox(height: 10),

                // Main content container
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.07),
                        Colors.white.withValues(alpha: 0.02),
                        Colors.white.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _goldAccent.withValues(alpha: 0.35),
                      width: 0.8,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Surah info badge
                      _buildSurahBadge(isDark: true),
                      const SizedBox(height: 10),

                      // Ornamental divider
                      _buildOrnamentalDivider(isDark: true),
                      const SizedBox(height: 10),

                      // Arabic verse text
                      Text(
                        verse.text,
                        textAlign: TextAlign.center,
                        textDirection: ui.TextDirection.rtl,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontFamily: 'UthmanicHafs1',
                          height: 1.7,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      // Translation (if available)
                      if (verse.translation.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _buildOrnamentalDivider(isDark: true),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.35),
                                Colors.black.withValues(alpha: 0.2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _goldAccent.withValues(alpha: 0.15),
                            ),
                          ),
                          child: Text(
                            verse.translation,
                            textAlign: TextAlign.center,
                            textDirection: ui.TextDirection.ltr,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 12,
                              height: 1.5,
                              fontFamily: isArabic
                                  ? 'IBM Plex Sans Arabic'
                                  : 'Georgia',
                              fontStyle: isArabic
                                  ? FontStyle.normal
                                  : FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 10),
                // Bottom ornamental footer
                _buildDarkFooter(),
                const SizedBox(height: 6),

                // App branding
                _buildBranding(isDark: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Light Mode Card - Warm cream/ivory with elegant accents
  Widget _buildLightModeCard() {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFB8962D),
            _goldAccent.withValues(alpha: 0.9),
            _lightGold,
            _goldAccent.withValues(alpha: 0.9),
            const Color(0xFFB8962D),
          ],
          stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: _goldAccent.withValues(alpha: 0.15),
            blurRadius: 30,
            spreadRadius: -5,
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFDF8),
              Color(0xFFF8F2E8),
              Color(0xFFFFFBF5),
              Color(0xFFF8F2E8),
              Color(0xFFFFFDF8),
            ],
            stops: [0.0, 0.25, 0.5, 0.75, 1.0],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            // Islamic pattern background
            Positioned.fill(
              child: CustomPaint(
                painter: IslamicPatternPainter(
                  primaryColor: const Color(0xFF8B7355),
                  opacity: 0.07,
                  isArabic: isArabic,
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Decorative header
                _buildLightHeader(),
                const SizedBox(height: 10),

                // Main content container
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _goldAccent.withValues(alpha: 0.3),
                      width: 0.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Surah info badge
                      _buildSurahBadge(isDark: false),
                      const SizedBox(height: 10),

                      // Elegant ornamental divider
                      _buildOrnamentalDivider(isDark: false),
                      const SizedBox(height: 10),

                      // Arabic verse text
                      Text(
                        verse.text,
                        textAlign: TextAlign.center,
                        textDirection: ui.TextDirection.rtl,
                        style: const TextStyle(
                          color: _lightTextPrimary,
                          fontSize: 20,
                          fontFamily: 'UthmanicHafs1',
                          height: 1.7,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      // Translation (if available)
                      if (verse.translation.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _buildOrnamentalDivider(isDark: false),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                _lightBg3.withValues(alpha: 0.45),
                                _lightBg3.withValues(alpha: 0.25),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _goldAccent.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Text(
                            verse.translation,
                            textAlign: TextAlign.center,
                            textDirection: isArabic
                                ? ui.TextDirection.rtl
                                : ui.TextDirection.ltr,
                            style: TextStyle(
                              color: _lightTextSecondary,
                              fontSize: 12,
                              height: 1.5,
                              fontFamily: isArabic
                                  ? 'IBM Plex Sans Arabic'
                                  : 'Georgia',
                              fontStyle: isArabic
                                  ? FontStyle.normal
                                  : FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 10),
                // Bottom ornamental footer
                _buildLightFooter(),
                const SizedBox(height: 6),

                // App branding
                _buildBranding(isDark: false),
              ],
            ),
          ],
        ),
      ),
    );
  }
  // ============ Dark Mode Components ============

  Widget _buildDarkHeader() {
    return Row(
      children: [
        Icon(
          FlutterIslamicIcons.crescentMoon,
          color: _goldAccent.withValues(alpha: 0.7),
          size: 10,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  _goldAccent.withValues(alpha: 0.5),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Icon(
            FlutterIslamicIcons.mosque,
            color: _goldAccent.withValues(alpha: 0.6),
            size: 16,
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _goldAccent.withValues(alpha: 0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Icon(
          FlutterIslamicIcons.crescentMoon,
          color: _goldAccent.withValues(alpha: 0.7),
          size: 10,
        ),
      ],
    );
  }

  Widget _buildDarkFooter() {
    return Row(
      children: [
        Icon(
          FlutterIslamicIcons.lantern,
          color: _goldAccent.withValues(alpha: 0.5),
          size: 10,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  _goldAccent.withValues(alpha: 0.4),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                FlutterIslamicIcons.crescentMoon,
                color: _goldAccent.withValues(alpha: 0.5),
                size: 7,
              ),
              const SizedBox(width: 5),
              Icon(
                FlutterIslamicIcons.quran2,
                color: _goldAccent.withValues(alpha: 0.6),
                size: 12,
              ),
              const SizedBox(width: 5),
              Icon(
                FlutterIslamicIcons.crescentMoon,
                color: _goldAccent.withValues(alpha: 0.5),
                size: 7,
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _goldAccent.withValues(alpha: 0.4),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Icon(
          FlutterIslamicIcons.lantern,
          color: _goldAccent.withValues(alpha: 0.5),
          size: 10,
        ),
      ],
    );
  }

  // ============ Light Mode Components ============

  Widget _buildLightHeader() {
    const accentColor = Color(0xFF8B6914);
    return Row(
      children: [
        Icon(
          FlutterIslamicIcons.crescentMoon,
          color: accentColor.withValues(alpha: 0.6),
          size: 10,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  accentColor.withValues(alpha: 0.4),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Icon(
            FlutterIslamicIcons.mosque,
            color: accentColor.withValues(alpha: 0.5),
            size: 16,
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  accentColor.withValues(alpha: 0.4),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Icon(
          FlutterIslamicIcons.crescentMoon,
          color: accentColor.withValues(alpha: 0.6),
          size: 10,
        ),
      ],
    );
  }

  Widget _buildLightFooter() {
    const accentColor = Color(0xFF8B6914);
    return Row(
      children: [
        Icon(
          FlutterIslamicIcons.lantern,
          color: accentColor.withValues(alpha: 0.4),
          size: 10,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  accentColor.withValues(alpha: 0.35),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                FlutterIslamicIcons.crescentMoon,
                color: accentColor.withValues(alpha: 0.4),
                size: 7,
              ),
              const SizedBox(width: 5),
              Icon(
                FlutterIslamicIcons.quran2,
                color: accentColor.withValues(alpha: 0.5),
                size: 12,
              ),
              const SizedBox(width: 5),
              Icon(
                FlutterIslamicIcons.crescentMoon,
                color: accentColor.withValues(alpha: 0.4),
                size: 7,
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  accentColor.withValues(alpha: 0.35),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Icon(
          FlutterIslamicIcons.lantern,
          color: accentColor.withValues(alpha: 0.4),
          size: 10,
        ),
      ],
    );
  }

  // ============ Shared Components ============

  Widget _buildSurahBadge({required bool isDark}) {
    final text = isBasmala
        ? 'بِسْمِ ٱللَّهِ'
        : isArabic
        ? 'سورة ${surahNameArabic ?? surah.name} ﴿${_toArabicNumber(displayVerseNumber)}﴾'
        : '${surah.name} : $displayVerseNumber';

    final bgColor = isDark
        ? _goldAccent.withValues(alpha: 0.1)
        : const Color(0xFF8B6914).withValues(alpha: 0.08);
    final borderColor = isDark
        ? _goldAccent.withValues(alpha: 0.35)
        : const Color(0xFF8B6914).withValues(alpha: 0.25);
    final textColor = isDark ? _goldAccent : const Color(0xFF8B6914);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            FlutterIslamicIcons.quran2,
            color: textColor.withValues(alpha: 0.8),
            size: 10,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFamily: 'UthmanicHafs1',
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            FlutterIslamicIcons.quran2,
            color: textColor.withValues(alpha: 0.8),
            size: 10,
          ),
        ],
      ),
    );
  }

  Widget _buildOrnamentalDivider({required bool isDark}) {
    final color = isDark ? _goldAccent : const Color(0xFF8B6914);
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 0.8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  color.withValues(alpha: isDark ? 0.45 : 0.35),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 2.5,
                height: 2.5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: isDark ? 0.5 : 0.4),
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                FlutterIslamicIcons.crescentMoon,
                color: color.withValues(alpha: isDark ? 0.7 : 0.55),
                size: 8,
              ),
              const SizedBox(width: 6),
              Container(
                width: 2.5,
                height: 2.5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: isDark ? 0.5 : 0.4),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            height: 0.8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: isDark ? 0.45 : 0.35),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBranding({required bool isDark}) {
    final color = isDark
        ? _goldAccent.withValues(alpha: 0.45)
        : const Color(0xFF8B6914).withValues(alpha: 0.35);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(FlutterIslamicIcons.mosque, color: color, size: 8),
        const SizedBox(width: 4),
        Text(
          'FurQan',
          style: TextStyle(
            color: color,
            fontSize: 9,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(width: 4),
        Icon(FlutterIslamicIcons.mosque, color: color, size: 8),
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
    final boundary =
        repaintBoundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;

    if (boundary == null) {
      throw Exception('Could not capture verse card');
    }

    final image = await boundary.toImage(pixelRatio: 3.0);
    final ByteData? byteData;
    try {
      byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    } finally {
      image.dispose();
    }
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
        : 'reading_verse_reference'.tr(
            namedArgs: {
              'ayah': Intl.getCurrentLocale().startsWith('ar')
                  ? toArabicDigits('$verseNumber')
                  : '$verseNumber',
              'surah': surah.name,
            },
          );

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: shareText,
        subject: 'reading_verse_subject'.tr(),
      ),
    );
  }
}
