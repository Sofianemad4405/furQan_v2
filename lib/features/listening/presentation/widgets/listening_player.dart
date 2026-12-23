import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:gap/gap.dart';
import '../../domain/entities/moshaf.dart';
import '../../domain/entities/reciter.dart';
import 'listening_progress.dart';

class ListeningPlayer extends StatelessWidget {
  const ListeningPlayer({
    super.key,
    required this.toolbar,
    required this.controls,
    required this.reciter,
    required this.moshaf,
    required this.reciterName,
    required this.number,
    required this.name,
    required this.arabicName,
    required this.place,
    required this.ayahCount,
    required this.duration,
    required this.isDefault,
    required this.onSelect,
    required this.onDefault,
    required this.slide,
    required this.scale,
  });
  final Widget toolbar;
  final Widget controls;
  final Reciter? reciter;
  final Moshaf? moshaf;
  final String reciterName;
  final int number;
  final String name;
  final String arabicName;
  final String place;
  final int ayahCount;
  final Duration? duration;
  final bool isDefault;
  final VoidCallback onSelect;
  final VoidCallback onDefault;
  final Animation<double> slide;
  final Animation<double> scale;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (isLandscape) {
          return _buildLandscapeLayout(context, isDark, isArabic, reciterName);
        }
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              children: [
                // Top Bar
                toolbar,
                const Gap(20),
                // Main Player Card
                _buildPlayerCard(context, isDark, isArabic, reciterName),
                const Gap(24),
                // Metadata Chips
                _buildMetadataChips(context, isDark),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Get localized revelation place
  String _getLocalizedRevelationPlace(String place, bool isArabic) {
    if (!isArabic) return place;
    switch (place.toLowerCase()) {
      case 'meccan':
      case 'makkah':
      case 'mecca':
        return 'مكية';
      case 'medinan':
      case 'madinah':
      case 'medina':
        return 'مدنية';
      default:
        return place;
    }
  }

  Widget _buildLandscapeLayout(
    BuildContext context,
    bool isDark,
    bool isArabic,
    String reciterName,
  ) {
    return Column(
      children: [
        toolbar,
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left Side: Info Card (Avatar, Names, Badge)
                Expanded(
                  flex: 4,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF0F172A).withValues(alpha: 0.6)
                          : Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.white,
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _reciterAvatar(context, 100),
                          const SizedBox(height: 16),

                          // Surah Info Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isDark ? Colors.white24 : Colors.black12,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.grey.withValues(alpha: 0.05),
                            ),
                            child: AnimatedBuilder(
                              animation: slide,
                              builder: (context, child) {
                                return Transform.translate(
                                  offset: Offset(slide.value, 0),
                                  child: Text(
                                    "${isArabic ? 'سورة' : 'SURAH'} ${localizeNumber(number, context)}",
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF059669),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Primary surah name
                          Text(
                            isArabic ? arabicName : name,
                            textDirection: isArabic
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              fontFamily: isArabic ? 'Amiri' : null,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          const SizedBox(height: 2),
                          // Secondary surah name
                          Text(
                            isArabic ? name : arabicName,
                            textDirection: isArabic
                                ? TextDirection.ltr
                                : TextDirection.rtl,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: isArabic ? null : 'Amiri',
                              fontSize: 14,
                              color: const Color(0xFF059669),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Reciter Name
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: RichText(
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark
                                          ? Colors.blueGrey[200]
                                          : Colors.blueGrey[600],
                                    ),
                                    children: [
                                      TextSpan(
                                        text:
                                            "${isArabic ? 'بصوت' : 'Recited by'} ",
                                        style: const TextStyle(
                                          fontFamily: "IBM Plex Sans Arabic",
                                        ),
                                      ),
                                      TextSpan(
                                        text: reciterName,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'IBM Plex Sans Arabic',
                                          fontSize: 14,
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: onSelect,
                                child: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          if (moshaf != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              moshaf!.getLocalizedName(
                                context.locale.languageCode,
                              ),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const Gap(16),
                // Right Side: Controls (Progress, Slider, Controls, Metadata)
                Expanded(
                  flex: 5,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF0F172A).withValues(alpha: 0.6)
                          : Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.white,
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Default Button
                          GestureDetector(
                            onTap: onDefault,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isDefault
                                    ? const Color(0xFF059669)
                                    : const Color(
                                        0xFF059669,
                                      ).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(
                                    0xFF059669,
                                  ).withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isDefault
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 14,
                                    color: isDefault
                                        ? Colors.white
                                        : const Color(0xFF059669),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isDefault
                                        ? (isArabic ? 'الافتراضي' : 'Default')
                                        : (isArabic
                                              ? 'حفظ كافتراضي'
                                              : 'Set as Default'),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isDefault
                                          ? Colors.white
                                          : const Color(0xFF059669),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          const ListeningProgress(),
                          const SizedBox(height: 24),
                          // Controls
                          controls,

                          const SizedBox(height: 24),
                          // Metadata (Revelation place etc)
                          Row(
                            children: [
                              _metaChip(
                                Icons.place_outlined,
                                isArabic ? "النوع" : "Type",
                                _getLocalizedRevelationPlace(place, isArabic),
                                isDark,
                              ),
                              const SizedBox(width: 12),
                              _metaChip(
                                Icons.format_list_numbered_rounded,
                                isArabic ? "الآيات" : "Ayahs",
                                isArabic
                                    ? toArabicDigits('$ayahCount')
                                    : '$ayahCount',
                                isDark,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _reciterAvatar(BuildContext context, double size) {
    final initial =
        reciter?.getLocalizedLetter(context.locale.languageCode) ?? '?';
    return Tooltip(
      message: 'listening_select_reciter'.tr(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onSelect,
        child: Stack(
          children: [
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF059669).withValues(alpha: 0.2),
                border: Border.all(
                  color: const Color(0xFF059669).withValues(alpha: 0.3),
                  width: 3,
                ),
              ),
              child: Text(
                initial,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: size * 0.35,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF6EE7B7)
                      : const Color(0xFF047857),
                ),
              ),
            ),
            const PositionedDirectional(
              end: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFF047857),
                child: Icon(Icons.edit, size: 17, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerCard(
    BuildContext context,
    bool isDark,
    bool isArabic,
    String reciterName,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF0F172A).withValues(alpha: 0.6)
            : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.white,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          _reciterAvatar(context, 140),
          const SizedBox(height: 32),

          // Surah Info
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark ? Colors.white24 : Colors.black12,
              ),
              borderRadius: BorderRadius.circular(20),
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.grey.withValues(alpha: 0.05),
            ),
            child: AnimatedBuilder(
              animation: slide,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(slide.value, 0),
                  child: Text(
                    "${isArabic ? 'سورة' : 'SURAH'} ${localizeNumber(number, context)}",
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF059669),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Primary surah name (Arabic when ar, English when en)
          Text(
            isArabic ? arabicName : name,
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              fontFamily: isArabic ? 'Amiri' : null,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          // Secondary surah name (English when ar, Arabic when en)
          Text(
            isArabic ? name : arabicName,
            textDirection: isArabic ? TextDirection.ltr : TextDirection.rtl,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: isArabic ? null : 'Amiri',
              fontSize: 18,
              color: const Color(0xFF059669),
            ),
          ),
          const SizedBox(height: 8),

          // Reciter Name
          GestureDetector(
            onTap: onSelect,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: RichText(
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 15,
                        color: isDark
                            ? Colors.blueGrey[200]
                            : Colors.blueGrey[600],
                      ),
                      children: [
                        TextSpan(
                          text: "${isArabic ? 'بصوت' : 'Recited by'} ",
                          style: const TextStyle(
                            fontFamily: "IBM Plex Sans Arabic",
                          ),
                        ),
                        TextSpan(
                          text: reciterName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'IBM Plex Sans Arabic',
                            fontSize: 17,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
          // Recitation (Moshaf) Name
          if (moshaf != null) ...[
            const SizedBox(height: 4),
            Text(
              moshaf!.getLocalizedName(context.locale.languageCode),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
          const SizedBox(height: 8),

          // Set as Default Button
          GestureDetector(
            onTap: onDefault,
            child: AnimatedBuilder(
              animation: scale,
              builder: (context, child) {
                return Transform.scale(scale: scale.value, child: child);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isDefault
                      ? const Color(0xFF059669)
                      : const Color(0xFF059669).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF059669).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                      child: Icon(
                        isDefault
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        key: ValueKey(isDefault),
                        size: 14,
                        color: isDefault
                            ? Colors.white
                            : const Color(0xFF059669),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isDefault
                          ? (isArabic ? 'الافتراضي' : 'Default')
                          : (isArabic ? 'حفظ كافتراضي' : 'Set as Default'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDefault
                            ? Colors.white
                            : const Color(0xFF059669),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          const ListeningProgress(),
          const SizedBox(height: 24),
          // Controls
          controls,
        ],
      ),
    );
  }

  Widget _buildMetadataChips(BuildContext context, bool isDark) {
    final isArabic = context.locale.languageCode == 'ar';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Row(
        children: [
          _metaChip(
            Icons.access_time_rounded,
            isArabic ? "المدة" : "Duration",
            formatListeningTime(context, duration ?? Duration.zero),
            isDark,
          ),
          const SizedBox(width: 12),
          _metaChip(
            Icons.place_outlined,
            isArabic ? "النوع" : "Type",
            _getLocalizedRevelationPlace(place, isArabic),
            isDark,
          ),
          const SizedBox(width: 12),
          _metaChip(
            Icons.format_list_numbered_rounded,
            isArabic ? "الآيات" : "Ayahs",
            isArabic ? toArabicDigits("$ayahCount") : "$ayahCount",
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _metaChip(IconData icon, String label, String value, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF0F172A).withValues(alpha: 0.5)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.05),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: const Color(0xFF059669)),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: Colors.grey,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
