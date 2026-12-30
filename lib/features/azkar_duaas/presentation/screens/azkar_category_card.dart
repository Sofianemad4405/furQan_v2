import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/features/azkar_duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/features/azkar_duaas/presentation/widgets/azkar_theme.dart';
import 'package:furqan/core/utils/responsive_ui.dart';

class AzkarCategoryCard extends StatelessWidget {
  final AzkarCategoryEntity category;
  final List<Color> gradient;
  final IconData icon;
  final bool isPlaying;
  final double playProgress;
  final bool isFeaturedNow;
  final VoidCallback onTap;
  final VoidCallback onPlayTap;
  final Responsive responsive;
  final bool isDark;

  const AzkarCategoryCard({
    super.key,
    required this.category,
    required this.gradient,
    required this.icon,
    required this.isPlaying,
    required this.playProgress,
    this.isFeaturedNow = false,
    required this.onTap,
    required this.onPlayTap,
    required this.responsive,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    // Adjust height based on orientation for better landscape display
    final cardHeight = responsive.isLandscape
        ? 120.0 // Taller in landscape
        : responsive.sp(110); // Even taller in portrait

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: cardHeight,
        margin: EdgeInsets.only(bottom: responsive.sp(8)),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(responsive.radius(20)),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withValues(alpha: 0.3),
              blurRadius: responsive.sp(12),
              offset: Offset(0, responsive.sp(4)),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(responsive.radius(20)),
          child: Stack(
            children: [
              // Big opacity category icon as background
              Positioned(
                right: responsive.sp(-10),
                top: responsive.sp(-20),
                child: Opacity(
                  opacity: 0.15,
                  child: Icon(
                    icon,
                    size: responsive.iconSize(100),
                    color: Colors.white,
                  ),
                ),
              ),

              // Progress bar overlay if playing
              if (isPlaying)
                Positioned(
                  left: 0,
                  bottom: 0,
                  top: 0,
                  child: Container(
                    width: MediaQuery.of(context).size.width * playProgress,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                ),

              // Content
              Padding(
                padding: EdgeInsets.all(responsive.sp(8)),
                child: Row(
                  children: [
                    // Category icon container
                    Container(
                      width: responsive.sp(45),
                      height: responsive.sp(45),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(
                          responsive.radius(16),
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          icon,
                          color: Colors.white,
                          size: responsive.iconSize(20),
                        ),
                      ),
                    ),
                    SizedBox(width: responsive.sp(12)),

                    // Title and count
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            category.title,
                            style: AzkarTheme.mainFont.copyWith(
                              fontSize: responsive.fontSize(16),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.1,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: responsive.sp(4)),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: responsive.sp(8),
                                  vertical: responsive.sp(2),
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(
                                    responsive.radius(12),
                                  ),
                                ),
                                child: Text(
                                  'adhkar_items_count'.tr(
                                    namedArgs: {
                                      'count': '${category.itemCount}',
                                    },
                                  ),
                                  style: AzkarTheme.mainFont.copyWith(
                                    fontSize: responsive.fontSize(10),
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.95),
                                  ),
                                ),
                              ),
                              if (isFeaturedNow) ...[
                                SizedBox(width: responsive.sp(6)),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: responsive.sp(8),
                                    vertical: responsive.sp(2),
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.28),
                                    borderRadius: BorderRadius.circular(
                                      responsive.radius(12),
                                    ),
                                  ),
                                  child: Text(
                                    context.locale.languageCode == 'ar'
                                        ? 'الآن'
                                        : 'Now',
                                    style: AzkarTheme.mainFont.copyWith(
                                      fontSize: responsive.fontSize(10),
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Play button and arrow
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (category.audioUrl.isNotEmpty)
                          GestureDetector(
                            onTap: onPlayTap,
                            child: Container(
                              padding: EdgeInsets.all(responsive.sp(6)),
                              decoration: BoxDecoration(
                                color: isPlaying
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.25),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: isPlaying
                                    ? gradient.first
                                    : Colors.white,
                                size: responsive.iconSize(18),
                              ),
                            ),
                          ),
                        SizedBox(height: responsive.sp(4)),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: responsive.iconSize(14),
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
