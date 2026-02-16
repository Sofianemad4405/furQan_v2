import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/features/reading/domain/entities/surah.dart';
import 'package:furqan/features/reading/domain/entities/verse.dart';
import 'package:furqan/core/services/deep_link_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Enhanced Islamic geometric pattern painter with crescent moon and stars
class IslamicPatternPainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;
  final double opacity;
  final bool isArabic;

  IslamicPatternPainter({
    this.primaryColor = const Color(0xFFD4AF37),
    this.secondaryColor = const Color(0xFFFFE4B5),
    this.opacity = 0.1,
    this.isArabic = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = primaryColor.withValues(alpha: opacity * 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Draw decorative border frame
    _drawDecorativeFrame(canvas, size, paint);

    // Draw 4 corner ornaments for a richer feel
    final cornerSize = size.width * 0.14;
    _drawArabesqueCorner(canvas, Offset.zero, cornerSize, paint, topLeft: true);
    _drawArabesqueCorner(
      canvas,
      Offset(size.width, 0),
      cornerSize,
      paint,
      topRight: true,
    );
    _drawArabesqueCorner(
      canvas,
      Offset(0, size.height),
      cornerSize,
      paint,
      bottomLeft: true,
    );
    _drawArabesqueCorner(
      canvas,
      Offset(size.width, size.height),
      cornerSize,
      paint,
      bottomRight: true,
    );

    // Draw subtle center diamond motif
    _drawCenterDiamond(canvas, size, paint);
  }

  void _drawDecorativeFrame(Canvas canvas, Size size, Paint paint) {
    const margin = 8.0;
    final rect = Rect.fromLTWH(
      margin,
      margin,
      size.width - margin * 2,
      size.height - margin * 2,
    );

    // Outer double line frame
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(16)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(4), const Radius.circular(14)),
      paint..strokeWidth = 0.5,
    );
    paint.strokeWidth = 0.8;
  }

  void _drawCenterDiamond(Canvas canvas, Size size, Paint paint) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.06;
    final path = Path()
      ..moveTo(cx, cy - r)
      ..lineTo(cx + r, cy)
      ..lineTo(cx, cy + r)
      ..lineTo(cx - r, cy)
      ..close();
    canvas.drawPath(path, paint);
  }

  // ignore: unused_element
  void _drawEightPointedStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint strokePaint,
    Paint fillPaint,
  ) {
    final path = Path();
    const points = 8;
    const innerRatio = 0.45;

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

    // Inner star detail
    final innerPath = Path();
    for (int i = 0; i < points * 2; i++) {
      final angle = (i * math.pi / points) - math.pi / 2 + math.pi / 8;
      final r = i.isEven ? radius * 0.5 : radius * 0.25;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);

      if (i == 0) {
        innerPath.moveTo(x, y);
      } else {
        innerPath.lineTo(x, y);
      }
    }
    innerPath.close();
    canvas.drawPath(innerPath, strokePaint);
  }

  // ignore: unused_element
  void _drawCrescentMoon(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, -math.pi / 4, math.pi * 1.5, false, paint);

    final innerRect = Rect.fromCircle(
      center: Offset(center.dx + radius * 0.4, center.dy - radius * 0.1),
      radius: radius * 0.8,
    );

    // Simple line-based crescent
    canvas.drawArc(innerRect, -math.pi / 4, math.pi * 1.5, false, paint);
  }

  // ignore: unused_element
  void _drawGeometricRosette(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(center, radius * 0.6, paint);

    for (int i = 0; i < 6; i++) {
      final angle = i * math.pi / 3;
      final x = center.dx + radius * 0.8 * math.cos(angle);
      final y = center.dy + radius * 0.8 * math.sin(angle);
      canvas.drawCircle(Offset(x, y), radius * 0.2, paint);
    }
  }

  // ignore: unused_element
  void _drawCornerOrnaments(
    Canvas canvas,
    Size size,
    Paint paint,
    Paint fillPaint,
  ) {
    final cornerSize = size.width * 0.18;

    // Top-left
    _drawArabesqueCorner(canvas, Offset.zero, cornerSize, paint, topLeft: true);
    // Top-right
    _drawArabesqueCorner(
      canvas,
      Offset(size.width, 0),
      cornerSize,
      paint,
      topRight: true,
    );
    // Bottom-left
    _drawArabesqueCorner(
      canvas,
      Offset(0, size.height),
      cornerSize,
      paint,
      bottomLeft: true,
    );
    // Bottom-right
    _drawArabesqueCorner(
      canvas,
      Offset(size.width, size.height),
      cornerSize,
      paint,
      bottomRight: true,
    );
  }

  void _drawArabesqueCorner(
    Canvas canvas,
    Offset corner,
    double size,
    Paint paint, {
    bool topLeft = false,
    bool topRight = false,
    bool bottomLeft = false,
    bool bottomRight = false,
  }) {
    final path = Path();

    if (topLeft) {
      path.moveTo(0, size);
      path.cubicTo(size * 0.2, size * 0.8, size * 0.8, size * 0.2, size, 0);
      path.moveTo(0, size * 0.6);
      path.cubicTo(
        size * 0.1,
        size * 0.5,
        size * 0.5,
        size * 0.1,
        size * 0.6,
        0,
      );
      canvas.drawCircle(Offset(size * 0.3, size * 0.3), 1.5, paint);
    } else if (topRight) {
      path.moveTo(corner.dx - size, 0);
      path.cubicTo(
        corner.dx - size * 0.8,
        size * 0.2,
        corner.dx - size * 0.2,
        size * 0.8,
        corner.dx,
        size,
      );
      path.moveTo(corner.dx - size * 0.6, 0);
      path.cubicTo(
        corner.dx - size * 0.5,
        size * 0.1,
        corner.dx - size * 0.1,
        size * 0.5,
        corner.dx,
        size * 0.6,
      );
      canvas.drawCircle(Offset(corner.dx - size * 0.3, size * 0.3), 1.5, paint);
    } else if (bottomLeft) {
      path.moveTo(size, corner.dy);
      path.cubicTo(
        size * 0.8,
        corner.dy - size * 0.2,
        size * 0.2,
        corner.dy - size * 0.8,
        0,
        corner.dy - size,
      );
      path.moveTo(size * 0.6, corner.dy);
      path.cubicTo(
        size * 0.5,
        corner.dy - size * 0.1,
        size * 0.1,
        corner.dy - size * 0.5,
        0,
        corner.dy - size * 0.6,
      );
      canvas.drawCircle(Offset(size * 0.3, corner.dy - size * 0.3), 1.5, paint);
    } else if (bottomRight) {
      path.moveTo(corner.dx, corner.dy - size);
      path.cubicTo(
        corner.dx - size * 0.2,
        corner.dy - size * 0.8,
        corner.dx - size * 0.8,
        corner.dy - size * 0.2,
        corner.dx - size,
        corner.dy,
      );
      path.moveTo(corner.dx, corner.dy - size * 0.6);
      path.cubicTo(
        corner.dx - size * 0.1,
        corner.dy - size * 0.5,
        corner.dx - size * 0.5,
        corner.dy - size * 0.1,
        corner.dx - size * 0.6,
        corner.dy,
      );
      canvas.drawCircle(
        Offset(corner.dx - size * 0.3, corner.dy - size * 0.3),
        1.5,
        paint,
      );
    }

    canvas.drawPath(path, paint);
  }

  // ignore: unused_element
  void _drawSideFloral(
    Canvas canvas,
    Offset center,
    Size size,
    Paint paint,
    Paint fillPaint, {
    required bool isLeft,
  }) {
    final radius = size.width * 0.08;
    final xOffset = isLeft ? radius * 0.5 : -radius * 0.5;

    // Draw lotus-like petals
    for (int i = 0; i < 5; i++) {
      final angle = (i - 2) * math.pi / 8;
      final petalPath = Path();
      final petalX =
          center.dx +
          xOffset +
          (isLeft ? 1 : -1) * radius * 0.3 * math.cos(angle);
      final petalY = center.dy + radius * 0.8 * math.sin(angle);

      petalPath.moveTo(center.dx + xOffset, center.dy);
      petalPath.quadraticBezierTo(
        center.dx + xOffset + (isLeft ? 1 : -1) * radius * 0.5,
        petalY,
        petalX,
        petalY,
      );

      canvas.drawPath(petalPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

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
                          fontFamily: 'Amiri',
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
                              fontFamily: isArabic ? 'Amiri' : 'Georgia',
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
                          fontFamily: 'Amiri',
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
                              fontFamily: isArabic ? 'Amiri' : 'Georgia',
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
                fontFamily: 'Amiri',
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

/* ============================================================================
 * ORIGINAL SHAREABLE VERSE CARD - COMMENTED FOR RESTORATION IF NEEDED
 * ============================================================================
 *
/// A beautifully designed Islamic verse card with locale-aware styling
class ShareableVerseCardOriginal extends StatelessWidget {
  final Verse verse;
  final Surah surah;
  final int displayVerseNumber;
  final bool isBasmala;
  final GlobalKey repaintBoundaryKey;
  final bool isArabic;

  const ShareableVerseCardOriginal({
    super.key,
    required this.verse,
    required this.surah,
    required this.displayVerseNumber,
    required this.repaintBoundaryKey,
    this.isBasmala = false,
    this.isArabic = true,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: repaintBoundaryKey,
      child: isArabic ? _buildArabicCard() : _buildEnglishCard(),
    );
  }

  /// Arabic-style card with rich Islamic decorations
  Widget _buildArabicCard() {
    return Container(
      width: 320,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D2818), Color(0xFF1A4D2E), Color(0xFF0D2818)],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4AF37).withValues(alpha: 0.2),
            blurRadius: 15,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: CustomPaint(
                painter: IslamicPatternPainter(
                  primaryColor: const Color(0xFFD4AF37),
                  opacity: 0.1,
                  isArabic: true,
                ),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildArabicHeader(),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.06),
                      Colors.white.withValues(alpha: 0.02),
                      Colors.white.withValues(alpha: 0.06),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    _buildSurahInfoArabic(),
                    const SizedBox(height: 12),
                    _buildGoldenDivider(),
                    const SizedBox(height: 12),
                    Text(
                      verse.text,
                      textAlign: TextAlign.center,
                      textDirection: ui.TextDirection.rtl,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontFamily: 'Amiri',
                        height: 1.8,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (verse.translation.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildGoldenDivider(),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(
                              0xFFD4AF37,
                            ).withValues(alpha: 0.15),
                          ),
                        ),
                        child: Text(
                          verse.translation,
                          textAlign: TextAlign.center,
                          textDirection: ui.TextDirection.rtl,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 12,
                            height: 1.6,
                            fontFamily: 'Amiri',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _buildBottomOrnament(),
              const SizedBox(height: 10),
              _buildBranding(),
            ],
          ),
        ],
      ),
    );
  }

  /// English-style card with elegant touches
  Widget _buildEnglishCard() {
    return Container(
      width: 320,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F0F1A)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE8D5B7).withValues(alpha: 0.4),
          width: 1.2,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: CustomPaint(
                painter: IslamicPatternPainter(
                  primaryColor: const Color(0xFFE8D5B7),
                  opacity: 0.05,
                  isArabic: false,
                ),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildEnglishHeader(),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFE8D5B7).withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    _buildSurahInfoEnglish(),
                    const SizedBox(height: 12),
                    _buildElegantDivider(),
                    const SizedBox(height: 12),
                    Text(
                      verse.text,
                      textAlign: TextAlign.center,
                      textDirection: ui.TextDirection.rtl,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontFamily: 'Amiri',
                        height: 1.8,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (verse.translation.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildElegantDivider(),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF4A90A4,
                          ).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          verse.translation,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13,
                            height: 1.6,
                            fontStyle: FontStyle.italic,
                            fontFamily: 'Georgia',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _buildElegantBottomOrnament(),
              const SizedBox(height: 10),
              _buildBranding(),
            ],
          ),
        ],
      ),
    );
  }

  // ============ Arabic Card Components ============

  Widget _buildArabicHeader() {
    return Column(
      children: [
        // Crescent and star decoration
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildMiniStar(),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.6),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                isBasmala
                    ? 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'
                    : '﴿ القرآن الكريم ﴾',
                style: const TextStyle(
                  color: Color(0xFFD4AF37),
                  fontSize: 14,
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            _buildMiniStar(),
          ],
        ),
      ],
    );
  }

  Widget _buildSurahInfoArabic() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFD4AF37).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.star_border, color: Color(0xFFD4AF37), size: 12),
          const SizedBox(width: 8),
          Text(
            isBasmala
                ? 'card_basmala_text'.tr()
                : 'card_surah_info'.tr(
                    namedArgs: {
                      'name': surah.name,
                      'number': _toArabicNumber(displayVerseNumber),
                    },
                  ),
            style: const TextStyle(
              color: Color(0xFFD4AF37),
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFamily: 'Amiri',
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.star_border, color: Color(0xFFD4AF37), size: 12),
        ],
      ),
    );
  }

  Widget _buildGoldenDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFFD4AF37).withValues(alpha: 0.6),
                ],
              ),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          child: const Icon(Icons.circle, color: Color(0xFFD4AF37), size: 4),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFD4AF37).withValues(alpha: 0.6),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomOrnament() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(child: _buildHorizontalOrnateLine(isLeft: true)),
        const SizedBox(width: 10),
        _buildMiniStar(),
        const SizedBox(width: 10),
        Expanded(child: _buildHorizontalOrnateLine(isLeft: false)),
      ],
    );
  }

  Widget _buildHorizontalOrnateLine({required bool isLeft}) {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isLeft
              ? [
                  Colors.transparent,
                  const Color(0xFFD4AF37).withValues(alpha: 0.6),
                ]
              : [
                  const Color(0xFFD4AF37).withValues(alpha: 0.6),
                  Colors.transparent,
                ],
        ),
      ),
    );
  }

  Widget _buildMiniStar() {
    return const Icon(Icons.auto_awesome, color: Color(0xFFD4AF37), size: 10);
  }

  // ============ English Card Components ============

  Widget _buildEnglishHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFFE8D5B7).withValues(alpha: 0.4),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFFE8D5B7).withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            isBasmala ? 'card_basmala_text'.tr() : 'card_noble_quran'.tr(),
            style: TextStyle(
              color: const Color(0xFFE8D5B7).withValues(alpha: 0.8),
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 1,
              fontFamily: 'Georgia',
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFE8D5B7).withValues(alpha: 0.4),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSurahInfoEnglish() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF4A90A4).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF4A90A4).withValues(alpha: 0.2),
        ),
      ),
      child: Text(
        isBasmala
            ? 'card_basmala_text'.tr()
            : 'card_surah_info'.tr(
                namedArgs: {
                  'name': surah.name,
                  'number': displayVerseNumber.toString(),
                },
              ),
        style: TextStyle(
          color: const Color(0xFFE8D5B7).withValues(alpha: 0.9),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildElegantDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFFE8D5B7).withValues(alpha: 0.3),
                ],
              ),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFE8D5B7).withValues(alpha: 0.4),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFE8D5B7).withValues(alpha: 0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildElegantBottomOrnament() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 40,
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                const Color(0xFFE8D5B7).withValues(alpha: 0.4),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.star, color: Color(0xFFE8D5B7), size: 10),
        const SizedBox(width: 8),
        Container(
          width: 40,
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFE8D5B7).withValues(alpha: 0.4),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ============ Shared Components ============

  Widget _buildBranding() {
    return Text(
      "FurQan",
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.3),
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 2,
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
*
* END OF ORIGINAL SHAREABLE VERSE CARD
* ============================================================================
*/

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

      // Deep link to the verse using https://alfurrqan.me
      final surahNumber = int.parse(surah.index);
      final link = buildAyahLink(surahNumber, verseNumber);

      final shareText = isBasmala
          ? 'Basmala from Surah ${surah.name}\n$link'
          : '$link';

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

  /// Shares valid deep link for the verse
  static Future<void> shareVerseLink({
    required Surah surah,
    required int verseNumber,
  }) async {
    final surahNumber = int.parse(surah.index);
    final link = buildAyahLink(surahNumber, verseNumber);
    await SharePlus.instance.share(
      ShareParams(text: link, subject: 'Quran Verse - FurQan App'),
    );
  }
}

/// Multi-verse shareable card for QCF Mushaf
/// Accepts multiple consecutive verses and hides translation when more than one verse
class MultiVerseShareableCard extends StatelessWidget {
  final List<VerseInfo> verses;
  final GlobalKey repaintBoundaryKey;
  final bool isArabic;
  final bool isDarkMode;

  const MultiVerseShareableCard({
    super.key,
    required this.verses,
    required this.repaintBoundaryKey,
    this.isArabic = true,
    this.isDarkMode = true,
  });

  // Islamic color palette
  static const Color _goldAccent = Color(0xFFD4AF37);
  static const Color _lightGold = Color(0xFFE8D5B7);

  // Light mode colors
  static const Color _lightTextPrimary = Color(0xFF1A2E1A);
  static const Color _lightTextSecondary = Color(0xFF3D5A3D);

  @override
  Widget build(BuildContext context) {
    if (verses.isEmpty) return const SizedBox.shrink();

    return RepaintBoundary(
      key: repaintBoundaryKey,
      child: isDarkMode ? _buildDarkModeCard() : _buildLightModeCard(),
    );
  }

  /// Dark Mode Card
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
                // Decorative header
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

                      // Verses
                      ..._buildVerses(isDark: true),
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

  /// Light Mode Card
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

                      // Ornamental divider
                      _buildOrnamentalDivider(isDark: false),
                      const SizedBox(height: 10),

                      // Verses
                      ..._buildVerses(isDark: false),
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

  List<Widget> _buildVerses({required bool isDark}) {
    final List<Widget> widgets = [];

    for (int i = 0; i < verses.length; i++) {
      final verse = verses[i];

      // Arabic text with ayah marker
      widgets.add(
        Text(
          '${verse.verseText} ۝${_toArabicNumber(verse.ayahNumber)}۝',
          textAlign: TextAlign.center,
          textDirection: ui.TextDirection.rtl,
          style: TextStyle(
            color: isDark ? Colors.white : _lightTextPrimary,
            fontSize: 20,
            fontFamily: 'Amiri',
            height: 1.7,
            fontWeight: FontWeight.w500,
          ),
        ),
      );

      // Add spacing between verses if multiple
      if (i < verses.length - 1) {
        widgets.add(const SizedBox(height: 12));
      }
    }

    return widgets;
  }

  String _toArabicNumber(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    String result = number.toString();
    for (int i = 0; i < english.length; i++) {
      result = result.replaceAll(english[i], arabic[i]);
    }
    return result;
  }

  Widget _buildSurahBadge({required bool isDark}) {
    final firstVerse = verses.first;
    final lastVerse = verses.last;

    String verseRangeText;
    if (verses.length == 1) {
      verseRangeText = isArabic
          ? 'آية ${_toArabicNumber(firstVerse.ayahNumber)}'
          : 'Verse ${firstVerse.ayahNumber}';
    } else {
      verseRangeText = isArabic
          ? 'آية ${_toArabicNumber(firstVerse.ayahNumber)} - ${_toArabicNumber(lastVerse.ayahNumber)}'
          : 'Verses ${firstVerse.ayahNumber}-${lastVerse.ayahNumber}';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  _goldAccent.withValues(alpha: 0.35),
                  _goldAccent.withValues(alpha: 0.25),
                ]
              : [
                  _goldAccent.withValues(alpha: 0.25),
                  _goldAccent.withValues(alpha: 0.15),
                ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _goldAccent.withValues(alpha: isDark ? 0.5 : 0.35),
        ),
      ),
      child: Column(
        children: [
          Text(
            isArabic ? firstVerse.surahNameArabic : firstVerse.surahNameEnglish,
            style: TextStyle(
              color: isDark ? _goldAccent : const Color(0xFF8B6F47),
              fontSize: 15,
              fontWeight: FontWeight.bold,
              fontFamily: isArabic ? 'Amiri' : null,
            ),
          ),
          Text(
            verseRangeText,
            style: TextStyle(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.75)
                  : _lightTextSecondary,
              fontSize: 10,
              fontFamily: isArabic ? 'Amiri' : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrnamentalDivider({required bool isDark}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildDividerOrnament(isDark: isDark),
        Container(
          width: 50,
          height: 1,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                isDark
                    ? _goldAccent.withValues(alpha: 0.5)
                    : _goldAccent.withValues(alpha: 0.35),
                Colors.transparent,
              ],
            ),
          ),
        ),
        _buildDividerOrnament(isDark: isDark),
      ],
    );
  }

  Widget _buildDividerOrnament({required bool isDark}) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: isDark ? _goldAccent : const Color(0xFF8B6F47),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildDarkHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          FlutterIslamicIcons.quran,
          size: 20,
          color: _goldAccent.withValues(alpha: 0.9),
        ),
        const SizedBox(width: 8),
        Text(
          isArabic ? 'القرآن الكريم' : 'The Holy Quran',
          style: TextStyle(
            color: _goldAccent.withValues(alpha: 0.95),
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: isArabic ? 'Amiri' : null,
            letterSpacing: isArabic ? 0 : 0.8,
          ),
        ),
        const SizedBox(width: 8),
        Icon(
          FlutterIslamicIcons.quran,
          size: 20,
          color: _goldAccent.withValues(alpha: 0.9),
        ),
      ],
    );
  }

  Widget _buildLightHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          FlutterIslamicIcons.quran,
          size: 20,
          color: Color(0xFF8B6F47),
        ),
        const SizedBox(width: 8),
        Text(
          isArabic ? 'القرآن الكريم' : 'The Holy Quran',
          style: TextStyle(
            color: const Color(0xFF8B6F47),
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: isArabic ? 'Amiri' : null,
            letterSpacing: isArabic ? 0 : 0.8,
          ),
        ),
        const SizedBox(width: 8),
        const Icon(
          FlutterIslamicIcons.quran,
          size: 20,
          color: Color(0xFF8B6F47),
        ),
      ],
    );
  }

  Widget _buildDarkFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        7,
        (i) => Container(
          width: i == 3 ? 4 : 2,
          height: i == 3 ? 4 : 2,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: _goldAccent.withValues(alpha: i == 3 ? 0.8 : 0.5),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildLightFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        7,
        (i) => Container(
          width: i == 3 ? 4 : 2,
          height: i == 3 ? 4 : 2,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: (i == 3 ? const Color(0xFF8B6F47) : const Color(0xFF8B6F47))
                .withValues(alpha: i == 3 ? 0.7 : 0.4),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildBranding({required bool isDark}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          FlutterIslamicIcons.mosque,
          size: 11,
          color: isDark
              ? Colors.white.withValues(alpha: 0.5)
              : _lightTextSecondary.withValues(alpha: 0.6),
        ),
        const SizedBox(width: 6),
        Text(
          'FurQan',
          style: TextStyle(
            color: isDark
                ? Colors.white.withValues(alpha: 0.55)
                : _lightTextSecondary.withValues(alpha: 0.65),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

/// Data class for verse information
class VerseInfo {
  final int surahNumber;
  final int ayahNumber;
  final String verseText;
  final String surahNameArabic;
  final String surahNameEnglish;

  VerseInfo({
    required this.surahNumber,
    required this.ayahNumber,
    required this.verseText,
    required this.surahNameArabic,
    required this.surahNameEnglish,
  });
}
