import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import '../prayer_list_item.dart';
import '../prayer_time_label.dart';
import '../prayer_day.dart';

class PrayerList extends StatelessWidget {
  const PrayerList({
    super.key,
    required this.animation,
    required this.prayers,
    required this.nextKey,
    required this.onEdit,
    required this.onReset,
  });
  final Animation<double> animation;
  final List<PrayerListItem> prayers;
  final String? nextKey;
  final ValueChanged<PrayerListItem> onEdit;
  final ValueChanged<String> onReset;
  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: prayers.asMap().entries.map((entry) {
        final index = entry.key;
        final prayer = entry.value;
        final status = prayerStatus(prayer, prayers, nextKey, DateTime.now());
        final isLandscape = responsive.isLandscape;

        return SlideTransition(
          position:
              Tween<Offset>(
                begin: const Offset(-0.2, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Interval(
                    0.3 + (index * 0.1),
                    1.0,
                    curve: Curves.easeOut,
                  ),
                ),
              ),
          child: Padding(
            // Reduced spacing in landscape
            padding: EdgeInsets.only(
              bottom: isLandscape ? 8 : responsive.sp(12),
            ),
            child: GestureDetector(
              onTap: () => _showPrayerBenefitDialog(
                context,
                prayer,
                status,
                isDark,
                responsive,
              ),
              child: _buildPrayerCard(
                context,
                prayer,
                status,
                isDark,
                responsive,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPrayerCard(
    BuildContext context,
    PrayerListItem prayer,
    PrayerStatus status,
    bool isDark,
    Responsive responsive,
  ) {
    final isNext = status == PrayerStatus.next;
    final isPassed = status == PrayerStatus.passed;
    final isLandscape = responsive.isLandscape;

    // Islamic-styled prayer tile
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLandscape ? 12 : responsive.sp(16),
        vertical: isLandscape ? 8 : responsive.sp(14),
      ),
      decoration: BoxDecoration(
        gradient: isNext
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        FurqanColors.emeraldDeep.withValues(alpha: 0.6),
                        const Color(0xFF065F46).withValues(alpha: 0.4),
                      ]
                    : [const Color(0xFFD1FAE5), const Color(0xFFECFDF5)],
              )
            : null,
        color: isNext
            ? null
            : isPassed
            ? (isDark
                  ? Colors.white.withValues(alpha: 0.03)
                  : Colors.grey.shade100.withValues(alpha: 0.7))
            : (isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.white.withValues(alpha: 0.8)),
        borderRadius: BorderRadius.circular(responsive.radius(16)),
        border: Border.all(
          color: isNext
              ? (isDark
                    ? FurqanColors.gold.withValues(alpha: 0.5)
                    : FurqanColors.emeraldBright)
              : isPassed
              ? (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.grey.shade300)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade200),
          width: isNext ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Prayer icon with ornament
          Stack(
            children: [
              Container(
                width: isLandscape ? 36 : responsive.sp(50),
                height: isLandscape ? 36 : responsive.sp(50),
                decoration: BoxDecoration(
                  gradient: isNext
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [FurqanColors.emerald, FurqanColors.emeraldBright],
                        )
                      : isPassed
                      ? LinearGradient(
                          colors: isDark
                              ? [Colors.grey.shade800, Colors.grey.shade700]
                              : [Colors.grey.shade300, Colors.grey.shade200],
                        )
                      : LinearGradient(
                          colors: isDark
                              ? [
                                  Colors.white.withValues(alpha: 0.1),
                                  Colors.white.withValues(alpha: 0.05),
                                ]
                              : [Colors.grey.shade200, Colors.grey.shade100],
                        ),
                  borderRadius: BorderRadius.circular(responsive.radius(14)),
                  border: Border.all(
                    color: isNext
                        ? FurqanColors.gold.withValues(alpha: 0.5)
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  prayer.icon,
                  color: isNext
                      ? Colors.white
                      : isPassed
                      ? (isDark ? Colors.grey.shade500 : Colors.grey.shade500)
                      : (isDark ? Colors.white60 : Colors.grey.shade600),
                  size: isLandscape ? 20 : responsive.iconSize(24),
                ),
              ),
              if (isPassed)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    padding: EdgeInsets.all(isLandscape ? 2 : responsive.sp(3)),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.grey.shade700
                          : Colors.grey.shade400,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? FurqanColors.nightRaised : Colors.white,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      FlutterIslamicIcons.mosque,
                      color: Colors.white,
                      size: isLandscape ? 8 : responsive.iconSize(10),
                    ),
                  ),
                ),
              if (isNext)
                Positioned(
                  right: -3,
                  top: -3,
                  child: Container(
                    width: isLandscape ? 10 : responsive.sp(14),
                    height: isLandscape ? 10 : responsive.sp(14),
                    decoration: BoxDecoration(
                      color: FurqanColors.gold,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? FurqanColors.emeraldDeep : Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(width: isLandscape ? 12 : responsive.sp(16)),

          // Prayer name and description
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prayer.name,
                  style: TextStyle(
                    fontWeight: isNext ? FontWeight.bold : FontWeight.w600,
                    // Smaller font in landscape
                    fontSize: isNext
                        ? (isLandscape ? 16 : responsive.fontSize(18))
                        : (isLandscape ? 14 : responsive.fontSize(16)),
                    fontFamily: FurqanType.arabicFamily,
                    color: isNext
                        ? (isDark
                              ? const Color(0xFF6EE7B7)
                              : const Color(0xFF065F46))
                        : isPassed
                        ? (isDark ? Colors.grey.shade500 : Colors.grey.shade600)
                        : (isDark ? Colors.white : Colors.black87),
                  ),
                ),
                SizedBox(height: responsive.sp(2)),
                Text(
                  prayer.description,
                  style: TextStyle(
                    fontSize: isLandscape ? 10 : responsive.fontSize(12),
                    color: isPassed
                        ? (isDark ? Colors.grey.shade600 : Colors.grey.shade500)
                        : (isDark ? Colors.white54 : Colors.grey.shade600),
                  ),
                ),
              ],
            ),
          ),

          // Time and status
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: isNext
                    ? EdgeInsets.symmetric(
                        horizontal: isLandscape ? 8 : responsive.sp(12),
                        vertical: isLandscape ? 4 : responsive.sp(6),
                      )
                    : EdgeInsets.zero,
                decoration: isNext
                    ? BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            FurqanColors.gold.withValues(alpha: 0.2),
                            FurqanColors.gold.withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(
                          responsive.radius(12),
                        ),
                        border: Border.all(
                          color: FurqanColors.gold.withValues(alpha: 0.3),
                        ),
                      )
                    : null,
                child: Text(
                  prayerTimeLabel(context, prayer.time),
                  style: TextStyle(
                    // Smaller font in landscape
                    fontSize: isNext
                        ? (isLandscape ? 16 : responsive.fontSize(20))
                        : (isLandscape ? 14 : responsive.fontSize(17)),
                    fontWeight: isNext ? FontWeight.bold : FontWeight.w600,
                    fontFamily: 'monospace',
                    color: isNext
                        ? (isDark
                              ? FurqanColors.gold
                              : FurqanColors.emeraldInk)
                        : isPassed
                        ? (isDark ? Colors.grey.shade600 : Colors.grey.shade500)
                        : (isDark ? Colors.white70 : Colors.black87),
                    // decoration: isPassed ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              SizedBox(height: isLandscape ? 4 : responsive.sp(6)),

              // Status badge
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isLandscape ? 8 : responsive.sp(10),
                  vertical: isLandscape ? 2 : responsive.sp(4),
                ),
                decoration: BoxDecoration(
                  gradient: isNext
                      ? const LinearGradient(
                          colors: [FurqanColors.emerald, FurqanColors.emeraldBright],
                        )
                      : null,
                  color: isNext
                      ? null
                      : isPassed
                      ? (isDark
                            ? Colors.grey.shade800.withValues(alpha: 0.5)
                            : Colors.grey.shade200)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.grey.shade100),
                  borderRadius: BorderRadius.circular(responsive.radius(20)),
                  border: isNext
                      ? Border.all(
                          color: FurqanColors.gold.withValues(alpha: 0.5),
                        )
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isNext) ...[
                      Icon(
                        FlutterIslamicIcons.ramadan,
                        color: Colors.white,
                        size: isLandscape ? 10 : responsive.iconSize(12),
                      ),
                      SizedBox(width: responsive.sp(4)),
                    ] else if (isPassed) ...[
                      Icon(
                        FlutterIslamicIcons.mosque,
                        color: isDark
                            ? Colors.grey.shade500
                            : Colors.grey.shade600,
                        size: isLandscape ? 10 : responsive.iconSize(12),
                      ),
                      SizedBox(width: responsive.sp(4)),
                    ],
                    Text(
                      isNext
                          ? 'prayer_next'.tr()
                          : isPassed
                          ? 'prayer_passed'.tr()
                          : 'prayer_upcoming'.tr(),
                      style: TextStyle(
                        fontSize: isLandscape ? 9 : responsive.fontSize(10),
                        fontWeight: FontWeight.w600,
                        color: isNext
                            ? Colors.white
                            : isPassed
                            ? (isDark
                                  ? Colors.grey.shade500
                                  : Colors.grey.shade600)
                            : (isDark ? Colors.white38 : Colors.grey.shade500),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (prayer.key != 'prayer_last_third') ...[
            SizedBox(width: isLandscape ? 8 : responsive.sp(12)),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onEdit(prayer),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(
                      Icons.edit_rounded,
                      size: isLandscape ? 16 : responsive.iconSize(18),
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                ),
                if (prayer.isCustomized) ...[
                  SizedBox(height: responsive.sp(4)),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onReset(prayer.key),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.restore_rounded,
                        size: isLandscape ? 16 : responsive.iconSize(18),
                        color: Colors.redAccent.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showPrayerBenefitDialog(
    BuildContext context,
    PrayerListItem prayer,
    PrayerStatus status,
    bool isDark,
    Responsive responsive,
  ) {
    // Skip if it's sunrise (not technically a prayer in this context)
    if (prayer.key == 'prayer_sunrise') return;

    const goldAccent = FurqanColors.gold;
    const primaryGreen = FurqanColors.emeraldBright;

    String stateMessage = '';
    switch (status) {
      case PrayerStatus.passed:
        stateMessage = 'prayer_state_missed'.tr();
        break;
      case PrayerStatus.next:
        stateMessage = 'prayer_state_next'.tr();
        break;
      case PrayerStatus.upcoming:
        stateMessage = 'prayer_state_future'.tr();
        break;
    }

    showDialog(
      context: context,
      builder: (context) {
        final size = MediaQuery.of(context).size;
        final isDialogLandscape = size.width > size.height;

        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: isDialogLandscape ? 500 : 400,
              maxHeight: isDialogLandscape
                  ? size.height * 0.85
                  : size.height * 0.7,
            ),
            padding: EdgeInsets.all(isDialogLandscape ? 16 : responsive.sp(24)),
            decoration: BoxDecoration(
              color: isDark ? FurqanColors.night : Colors.white,
              borderRadius: BorderRadius.circular(responsive.radius(24)),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : primaryGreen.withValues(alpha: 0.1),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prayer.name,
                              style: TextStyle(
                                fontSize: isDialogLandscape
                                    ? 18
                                    : responsive.fontSize(22),
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : primaryGreen,
                              ),
                            ),
                            Text(
                              prayerTimeLabel(context, prayer.time),
                              style: TextStyle(
                                fontSize: isDialogLandscape
                                    ? 12
                                    : responsive.fontSize(14),
                                color: isDark ? Colors.white38 : Colors.black38,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close,
                          size: isDialogLandscape
                              ? 18
                              : responsive.iconSize(20),
                        ),
                        color: isDark ? Colors.white30 : Colors.black26,
                      ),
                    ],
                  ),
                  Divider(
                    height: isDialogLandscape ? 20 : responsive.sp(32),
                    color: isDark
                        ? Colors.white10
                        : Colors.black.withValues(alpha: 0.05),
                  ),

                  // Benefit
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(
                      isDialogLandscape ? 12 : responsive.sp(16),
                    ),
                    decoration: BoxDecoration(
                      color: primaryGreen.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(
                        responsive.radius(12),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${prayer.key}_benefit'.tr(),
                          style: TextStyle(
                            fontSize: isDialogLandscape
                                ? 12
                                : responsive.fontSize(14),
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white70 : Colors.black87,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: isDialogLandscape ? 12 : responsive.sp(20)),

                  // Hadith
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            FlutterIslamicIcons.quran,
                            color: goldAccent,
                            size: isDialogLandscape ? 16 : 20,
                          ),
                          const SizedBox(width: FurqanSpace.sm),
                          Text(
                            'prayer_hadith'.tr(),
                            style: TextStyle(
                              fontSize: isDialogLandscape
                                  ? 10
                                  : responsive.fontSize(12),
                              fontWeight: FontWeight.bold,
                              color: goldAccent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: FurqanSpace.sm),
                      Text(
                        // Show Friday hadith if it's Friday and prayer is Dhuhr/Jumuah
                        (DateTime.now().weekday == DateTime.friday &&
                                (prayer.key == 'prayer_dhuhr' ||
                                    prayer.key == 'prayer_jumuah'))
                            ? 'prayer_friday_hadith'.tr()
                            : '${prayer.key}_hadith'.tr(),
                        style: TextStyle(
                          fontSize: isDialogLandscape
                              ? 12
                              : responsive.fontSize(14),
                          fontStyle: FontStyle.italic,
                          color: isDark ? Colors.white60 : Colors.black54,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: FurqanSpace.sm),
                      Text(
                        // Show Friday hadith source if it's Friday and prayer is Dhuhr/Jumuah
                        (DateTime.now().weekday == DateTime.friday &&
                                (prayer.key == 'prayer_dhuhr' ||
                                    prayer.key == 'prayer_jumuah'))
                            ? '${'prayer_hadith_source'.tr()}: ${'prayer_friday_hadith_source'.tr()}'
                            : '${'prayer_hadith_source'.tr()}: ${'${prayer.key}_source'.tr()}',
                        style: TextStyle(
                          fontSize: isDialogLandscape
                              ? 9
                              : responsive.fontSize(10),
                          color: isDark ? Colors.white24 : Colors.black26,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: isDialogLandscape ? 12 : responsive.sp(20)),

                  // State Message
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDialogLandscape ? 10 : responsive.sp(12),
                      vertical: isDialogLandscape ? 6 : responsive.sp(8),
                    ),
                    decoration: BoxDecoration(
                      color: goldAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(responsive.radius(8)),
                      border: Border.all(
                        color: goldAccent.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      stateMessage,
                      style: TextStyle(
                        fontSize: isDialogLandscape
                            ? 10
                            : responsive.fontSize(12),
                        color: isDark
                            ? goldAccent.withValues(alpha: 0.8)
                            : Colors.brown,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
