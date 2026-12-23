import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/core/constants/challenges.dart';
import 'package:furqan/features/stats/presentation/widgets/info_dialog.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class StatsDialogs {
  const StatsDialogs(this.surahs);
  final List<SurahMeta> surahs;

  void showSurahDetails(
    BuildContext context,
    List<int> surahIds, {
    List<Map<String, int>>? ayahsRead,
  }) {
    if (surahIds.isEmpty && (ayahsRead == null || ayahsRead.isEmpty)) return;
    final isArabic = context.locale.languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;

    showDialog(
      context: context,
      builder: (context) {
        return Center(
          child: Container(
            margin: EdgeInsets.symmetric(
              horizontal: isLandscape ? responsive.wp(10) : responsive.sp(24),
              vertical: isLandscape ? responsive.hp(5) : responsive.sp(24),
            ),
            width: isLandscape
                ? MediaQuery.of(context).size.width * 0.6
                : MediaQuery.of(context).size.width * 0.85,
            constraints: BoxConstraints(
              maxHeight:
                  MediaQuery.of(context).size.height *
                  (isLandscape ? 0.85 : 0.7),
            ),
            child: Material(
              color: isDark ? FurqanColors.night : Colors.white,
              borderRadius: BorderRadius.circular(responsive.radius(16)),
              elevation: 24,
              child: Padding(
                padding: EdgeInsets.all(
                  isLandscape ? responsive.sp(16) : responsive.sp(24),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(responsive.sp(8)),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF059669,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(
                              responsive.radius(12),
                            ),
                          ),
                          child: Icon(
                            Icons.menu_book_rounded,
                            color: FurqanColors.emerald,
                            size: responsive.iconSize(isLandscape ? 18 : 22),
                          ),
                        ),
                        SizedBox(width: responsive.sp(12)),
                        Expanded(
                          child: Text(
                            ayahsRead != null
                                ? 'stats_ayahs_read'.tr()
                                : 'stats_surahs_read'.tr(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: responsive.fontSize(
                                isLandscape ? 16 : 18,
                              ),
                              color: isDark ? Colors.white : Colors.black,
                              fontFamily: isArabic
                                  ? FurqanType.arabicFamily
                                  : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: responsive.vsp(isLandscape ? 12 : 20)),

                    // List Content
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: ayahsRead != null
                            ? ayahsRead.length
                            : surahIds.length,
                        separatorBuilder: (_, __) =>
                            SizedBox(height: responsive.vsp(8)),
                        itemBuilder: (context, index) {
                          if (ayahsRead != null) {
                            final entry = ayahsRead[index];
                            final surahIdx = entry['surah'] ?? 0;
                            final verseIdx = entry['verse'] ?? 0;
                            final meta = surahs
                                .where((s) => int.tryParse(s.index) == surahIdx)
                                .firstOrNull;
                            final surahName = meta != null
                                ? (isArabic ? meta.titleAr : meta.title)
                                : 'common_surah'.tr();

                            return Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: responsive.sp(12),
                                vertical: responsive.vsp(10),
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.03)
                                    : Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(
                                  responsive.radius(12),
                                ),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.05)
                                      : Colors.grey.shade200,
                                ),
                              ),
                              child: Text(
                                'quran_verse_from_surah'.tr(
                                  namedArgs: {
                                    'verse': localizeNumber(verseIdx, context),
                                    'surah': surahName,
                                  },
                                ),
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.black87,
                                  fontSize: responsive.fontSize(14),
                                  fontWeight: FontWeight.w500,
                                  fontFamily: isArabic
                                      ? FurqanType.arabicFamily
                                      : null,
                                ),
                              ),
                            );
                          }

                          final id = surahIds[index];
                          final meta = surahs
                              .where((s) => int.tryParse(s.index) == id)
                              .firstOrNull;
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: responsive.sp(12),
                              vertical: responsive.vsp(10),
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.03)
                                  : Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(
                                responsive.radius(12),
                              ),

                              border: Border.all(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.05)
                                    : Colors.grey.shade200,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  localizeNumber(id, context),
                                  style: TextStyle(
                                    color: FurqanColors.emerald,
                                    fontWeight: FontWeight.bold,
                                    fontSize: responsive.fontSize(14),
                                  ),
                                ),
                                SizedBox(width: responsive.sp(12)),
                                Expanded(
                                  child: Text(
                                    meta != null
                                        ? (isArabic ? meta.titleAr : meta.title)
                                        : "${'common_surah'.tr()} ${localizeNumber(id, context)}",
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black,
                                      fontWeight: FontWeight.w600,
                                      fontSize: responsive.fontSize(14),
                                      fontFamily: isArabic
                                          ? FurqanType.arabicFamily
                                          : null,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: responsive.iconSize(16),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: responsive.vsp(isLandscape ? 12 : 20)),

                    // Close Button
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            vertical: responsive.vsp(12),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              responsive.radius(12),
                            ),
                          ),
                        ),
                        child: Text(
                          'common_close'.tr(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: responsive.fontSize(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void showChallengeDetails(BuildContext context, List<int> challengeIds) {
    if (challengeIds.isEmpty) return;
    final isArabic = context.locale.languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;

    showDialog(
      context: context,
      builder: (context) {
        return Center(
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(
              horizontal: responsive.sp(isLandscape ? 32 : 16),
            ),
            child: Container(
              width: isLandscape
                  ? MediaQuery.of(context).size.width * 0.6
                  : double.infinity,
              constraints: BoxConstraints(
                maxHeight:
                    MediaQuery.of(context).size.height *
                    (isLandscape ? 0.85 : 0.7),
              ),
              decoration: BoxDecoration(
                color: isDark ? FurqanColors.night : Colors.white,
                borderRadius: BorderRadius.circular(responsive.radius(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with gradient
                  Container(
                    margin: EdgeInsets.all(
                      responsive.sp(isLandscape ? 12 : 16),
                    ),
                    padding: EdgeInsets.all(
                      responsive.sp(isLandscape ? 10 : 20),
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.orange.withValues(alpha: 0.2),
                          Colors.amber.withValues(alpha: 0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(
                        responsive.radius(20),
                      ),
                      border: Border.all(
                        color: Colors.orange.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(
                            responsive.sp(isLandscape ? 8 : 12),
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.emoji_events,
                            color: Colors.orange,
                            size: responsive.iconSize(isLandscape ? 20 : 28),
                          ),
                        ),
                        SizedBox(width: responsive.sp(16)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'stats_challenges_done'.tr(),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: responsive.fontSize(
                                    isLandscape ? 12 : 18,
                                  ),
                                  color: isDark ? Colors.white : Colors.black87,
                                  fontFamily: isArabic
                                      ? FurqanType.arabicFamily
                                      : null,
                                ),
                              ),
                              if (!isLandscape)
                                SizedBox(height: responsive.sp(4)),
                              Text(
                                isArabic
                                    ? '${challengeIds.length} تحديات مكتملة'
                                    : '${challengeIds.length} challenges completed',
                                style: TextStyle(
                                  fontSize: responsive.fontSize(10),
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.black54,
                                  fontFamily: isArabic
                                      ? FurqanType.arabicFamily
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Challenge list
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.symmetric(
                        horizontal: responsive.sp(isLandscape ? 12 : 16),
                      ),
                      itemCount: challengeIds.length,
                      itemBuilder: (context, index) {
                        final id = challengeIds[index];
                        final template = kDailyChallengesTemplates
                            .where((t) => t['id'] == id)
                            .firstOrNull;
                        return Container(
                          margin: EdgeInsets.only(
                            bottom: responsive.vsp(isLandscape ? 8 : 12),
                          ),
                          padding: EdgeInsets.all(
                            responsive.sp(isLandscape ? 6 : 16),
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(
                              responsive.radius(16),
                            ),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Row(
                            children: [
                              // Icon with background
                              Container(
                                width: responsive.sp(isLandscape ? 24 : 44),
                                height: responsive.sp(isLandscape ? 24 : 44),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(
                                    responsive.radius(12),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: template != null
                                    ? Icon(
                                        getChallengeIcon(
                                          template['icon'] as String,
                                        ).icon,
                                        color: getChallengeIcon(
                                          template['icon'] as String,
                                        ).color,
                                        size: responsive.iconSize(
                                          isLandscape ? 18 : 22,
                                        ),
                                      )
                                    : Icon(
                                        Icons.emoji_events,
                                        color: Colors.orange,
                                        size: responsive.iconSize(
                                          isLandscape ? 18 : 22,
                                        ),
                                      ),
                              ),
                              SizedBox(width: responsive.sp(14)),
                              // Title
                              Expanded(
                                child: Text(
                                  (template != null
                                          ? (isArabic
                                                ? template['title_ar']
                                                : template['title'])
                                          : "${'stats_challenges_done'.tr()} #$id") ??
                                      "",
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white
                                        : Colors.black87,
                                    fontWeight: FontWeight.w600,
                                    fontSize: responsive.fontSize(
                                      isLandscape ? 10 : 14,
                                    ),
                                    fontFamily: isArabic
                                        ? FurqanType.arabicFamily
                                        : null,
                                  ),
                                ),
                              ),
                              // Checkmark
                              Container(
                                padding: EdgeInsets.all(responsive.sp(6)),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF10B981,
                                  ).withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  color: FurqanColors.emeraldBright,
                                  size: responsive.iconSize(12),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // Bottom button with safe area
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      responsive.sp(isLandscape ? 12 : 16),
                      responsive.sp(isLandscape ? 4 : 8),
                      responsive.sp(isLandscape ? 12 : 16),
                      responsive.sp(isLandscape ? 8 : 16),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            vertical: responsive.vsp(isLandscape ? 12 : 16),
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              responsive.radius(14),
                            ),
                          ),
                        ),
                        child: Text(
                          'common_close'.tr(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: responsive.fontSize(12),
                            fontFamily: isArabic
                                ? FurqanType.arabicFamily
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      barrierDismissible: true,
    );
  }

  void showInfoDialog(
    BuildContext context,
    String title,
    String subtitle,
    dynamic icon, // Changed from IconData to handle emoji strings
    Color color,
    List<Color>? gradientColors,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => InfoDialog(
        title: title,
        subtitle: subtitle,
        icon: icon,
        iconColor: color,
        gradientColors: gradientColors,
      ),
    );
  }
}
