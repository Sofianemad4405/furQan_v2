import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/settings/data/models/liked_ayah_display.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class IslamicAyahCard extends StatelessWidget {
  final LikedAyahDisplay ayah;
  final bool isDark;
  final VoidCallback onToggleExpand;
  final VoidCallback onUnlike;
  final VoidCallback? onTap;

  const IslamicAyahCard({
    super.key,
    required this.ayah,
    required this.isDark,
    required this.onToggleExpand,
    required this.onUnlike,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            decoration: BoxDecoration(
              gradient: isDark
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF6366F1).withValues(alpha: 0.15),
                        const Color(0xFF0F172A).withValues(alpha: 0.6),
                      ],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.9),
                        Colors.white.withValues(alpha: 0.6),
                      ],
                    ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.15)
                    : Colors.black.withValues(alpha: 0.05),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? const Color(0xFF6366F1).withValues(alpha: 0.15)
                      : Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Stack(
              children: [
            // Islamic decorative pattern overlay
            Positioned(
              top: -20,
              right: -20,
              child: Opacity(
                opacity: isDark ? 0.05 : 0.08,
                child: const Icon(
                  Icons.brightness_1,
                  size: 100,
                  color: Color(0xFF10B981),
                ),
              ),
            ),
            Positioned(
              bottom: -30,
              left: -30,
              child: Opacity(
                opacity: isDark ? 0.03 : 0.05,
                child: const Icon(
                  Icons.auto_awesome,
                  size: 80,
                  color: Color(0xFFD4AF37),
                ),
              ),
            ),

            // Main content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header row with surah info and actions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Surah badge
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF10B981), Color(0xFF059669)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF10B981,
                                ).withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.auto_stories_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  isArabic
                                      ? "${ayah.surahNameAr} • ${localizeNumber(ayah.verseNumber, context)}"
                                      : "${ayah.surahName} • ${ayah.verseNumber}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontFamily: isArabic
                                        ? 'IBM Plex Sans Arabic'
                                        : null,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Actions row
                      Row(
                        children: [
                          // Verse number ornament
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark
                                    ? const Color(
                                        0xFFD4AF37,
                                      ).withValues(alpha: 0.6)
                                    : const Color(0xFFD4AF37),
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                localizeNumber(ayah.verseNumber, context),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: isArabic
                                      ? 'IBM Plex Sans Arabic'
                                      : null,
                                  color: isDark
                                      ? const Color(0xFFD4AF37)
                                      : const Color(0xFFB8860B),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Delete button
                          GestureDetector(
                            onTap: onUnlike,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.red.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: Colors.redAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Arabic Ayah text
                  GestureDetector(
                    onTap: onTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.black.withValues(alpha: 0.2)
                            : Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFFD4AF37).withValues(alpha: 0.2)
                              : const Color(0xFFD4AF37).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          // Bismillah ornament
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildOrnament(isDark),
                              const SizedBox(width: 12),
                              Icon(
                                Icons.star,
                                size: 8,
                                color: isDark
                                    ? const Color(
                                        0xFFD4AF37,
                                      ).withValues(alpha: 0.6)
                                    : const Color(0xFFD4AF37),
                              ),
                              const SizedBox(width: 12),
                              _buildOrnament(isDark, flip: true),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            ayah.text,
                            textAlign: TextAlign.center,
                            textDirection: ui.TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 24,
                              height: 2.0,
                              color: isDark ? Colors.white : Colors.black87,
                              shadows: isDark
                                  ? [
                                      Shadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.3,
                                        ),
                                        blurRadius: 4,
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Bottom ornament
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildOrnament(isDark),
                              const SizedBox(width: 12),
                              Icon(
                                Icons.star,
                                size: 8,
                                color: isDark
                                    ? const Color(
                                        0xFFD4AF37,
                                      ).withValues(alpha: 0.6)
                                    : const Color(0xFFD4AF37),
                              ),
                              const SizedBox(width: 12),
                              _buildOrnament(isDark, flip: true),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Translation section (expandable)
                  if (ayah.isExpanded) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF10B981).withValues(alpha: 0.1)
                            : const Color(0xFF10B981).withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF10B981).withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.translate_rounded,
                                size: 16,
                                color: isDark
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF059669),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "quran_translation".tr(),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: isArabic
                                      ? 'IBM Plex Sans Arabic'
                                      : null,
                                  color: isDark
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFF059669),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            ayah.translation,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.6,

                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                            textDirection: ui.TextDirection.ltr,
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),

                  // Expand/Collapse button
                  GestureDetector(
                    onTap: onToggleExpand,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.grey.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            ayah.isExpanded
                                ? "settings_hide_translation".tr()
                                : "settings_show_translation".tr(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              fontFamily: isArabic
                                  ? 'IBM Plex Sans Arabic'
                                  : null,
                              color: isDark ? Colors.white60 : Colors.black45,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            ayah.isExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: isDark ? Colors.white60 : Colors.black45,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
      ),
    );
  }

  /// Ahkam W fatawy Ahmed Nabil Bonga
  

  Widget _buildOrnament(bool isDark, {bool flip = false}) {
    return Transform.scale(
      scaleX: flip ? -1 : 1,
      child: SizedBox(
        width: 40,
        height: 4,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                isDark
                    ? const Color(0xFFD4AF37).withValues(alpha: 0.6)
                    : const Color(0xFFD4AF37),
                isDark
                    ? const Color(0xFFD4AF37).withValues(alpha: 0.1)
                    : const Color(0xFFD4AF37).withValues(alpha: 0.2),
              ],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}
