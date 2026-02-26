import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/zikr_item_entity.dart';
import 'package:easy_localization/easy_localization.dart';

class ShareableZikrCard extends StatelessWidget {
  final ZikrItemEntity zikr;
  final String categoryName;
  final bool isArabic;
  final bool isDarkMode;
  final GlobalKey repaintBoundaryKey;

  const ShareableZikrCard({
    super.key,
    required this.zikr,
    required this.categoryName,
    required this.repaintBoundaryKey,
    this.isArabic = true,
    this.isDarkMode = true,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: repaintBoundaryKey,
      child: isDarkMode
          ? _buildDarkModeCard(context)
          : _buildLightModeCard(context),
    );
  }

  /// Dark Mode: Elegant and minimal
  Widget _buildDarkModeCard(BuildContext context) {
    return _buildCard(
      context: context,
      backgroundColor: const Color(0xFF1E293B), // Slate 800
      primaryColor: const Color(0xFF10B981), // Emerald 500
      textColor: Colors.white,
      subTextColor: Colors.white70,
    );
  }

  /// Light Mode: Clean and airy
  Widget _buildLightModeCard(BuildContext context) {
    return _buildCard(
      context: context,
      backgroundColor: const Color(0xFFF8FAFC), // Slate 50
      primaryColor: const Color(0xFF059669), // Emerald 600
      textColor: const Color(0xFF0F172A), // Slate 900
      subTextColor: const Color(0xFF475569), // Slate 600
    );
  }

  Widget _buildCard({
    required BuildContext context,
    required Color backgroundColor,
    required Color primaryColor,
    required Color textColor,
    required Color subTextColor,
  }) {
    // We use a broader width to fulfill "make the card width more bigger"
    return Container(
      width: 500,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 40,
            spreadRadius: 0,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Elegant minimal header with category name
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                FlutterIslamicIcons.quran2,
                color: primaryColor.withValues(alpha: 0.8),
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                categoryName,
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                FlutterIslamicIcons.quran2,
                color: primaryColor.withValues(alpha: 0.8),
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Zikr Arabic Text
          Text(
            zikr.arabicText,
            textAlign: TextAlign.center,
            textDirection: ui.TextDirection.rtl,
            style: TextStyle(
              color: textColor,
              fontSize: 28,
              fontFamily: 'Amiri',
              height: 2.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 32),

          Container(
            height: 1,
            width: 120,
            color: primaryColor.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 24),

          // Footer info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Branding
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      FlutterIslamicIcons.quran,
                      size: 14,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'FurQan',
                    style: TextStyle(
                      color: subTextColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              // Target count
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(
                      FlutterIslamicIcons.prayingPerson,
                      size: 14,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${'azkar_target'.tr()} ${localizeNumber(zikr.repeatCount, context)}',
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
