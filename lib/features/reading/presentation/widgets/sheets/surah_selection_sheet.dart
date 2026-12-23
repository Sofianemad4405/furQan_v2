import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';

/// Shows a bottom sheet for selecting a surah.
/// Returns the selected surah index (1-based) or null if cancelled.
Future<int?> showSurahSelectionSheet({
  required BuildContext context,
  required List<SurahMeta> surahs,
  int? currentSurahIndex,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => SurahSelectionSheet(
      surahs: surahs,
      currentSurahIndex: currentSurahIndex,
    ),
  );
}

class SurahSelectionSheet extends StatefulWidget {
  const SurahSelectionSheet({
    super.key,
    required this.surahs,
    this.currentSurahIndex,
  });

  final List<SurahMeta> surahs;
  final int? currentSurahIndex;

  @override
  State<SurahSelectionSheet> createState() => _SurahSelectionSheetState();
}

class _SurahSelectionSheetState extends State<SurahSelectionSheet> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  List<SurahMeta> get _filteredSurahs {
    if (_searchQuery.isEmpty) return widget.surahs;
    return widget.surahs.where((surah) {
      return surah.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          surah.titleAr.contains(_searchQuery) ||
          surah.titleEn.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  String _localizeNumber(String input, BuildContext context) {
    if (context.locale.languageCode != 'ar') return input;
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

    for (int i = 0; i < english.length; i++) {
      input = input.replaceAll(english[i], arabic[i]);
    }
    return input;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    // Use almost full screen in landscape for better scrolling
    final sheetHeight = isLandscape
        ? MediaQuery.of(context).size.height * 0.95
        : MediaQuery.of(context).size.height * 0.7;
    final borderRadius = isLandscape ? 16.0 : 24.0;

    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(borderRadius)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: isLandscape && keyboardHeight > 0
              ? MediaQuery.of(context).size.height * 0.5
              : sheetHeight,
          decoration: BoxDecoration(
            gradient: isDark
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      FurqanColors.nightRaised.withValues(alpha: 0.95),
                      FurqanColors.night.withValues(alpha: 0.98),
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.95),
                      Colors.white.withValues(alpha: 0.98),
                    ],
                  ),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(borderRadius),
            ),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? Colors.white10
                    : Colors.black.withValues(alpha: 0.05),
                width: 1,
              ),
            ),
          ),
          child: Column(
            children: [
              // Modern Header with decorative elements
              Container(
                padding: const EdgeInsets.fromLTRB(24, 20, 20, 18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            FurqanColors.emeraldBright.withValues(alpha: 0.08),
                            FurqanColors.emerald.withValues(alpha: 0.03),
                          ]
                        : [
                            FurqanColors.emeraldBright.withValues(alpha: 0.05),
                            Colors.white.withValues(alpha: 0.9),
                          ],
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    // Islamic Icon
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [FurqanColors.emerald, FurqanColors.emeraldBright],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.3),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        FlutterIslamicIcons.quran,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'reading_select_surah'.tr(),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              fontFamily: context.locale.languageCode == 'ar'
                                  ? FurqanType.arabicFamily
                                  : null,
                              color: isDark
                                  ? Colors.white
                                  : FurqanColors.night,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: FurqanSpace.xxs),
                          Row(
                            children: [
                              Icon(
                                FlutterIslamicIcons.quran,
                                size: 11,
                                color: const Color(
                                  0xFF10B981,
                                ).withValues(alpha: 0.7),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                _localizeNumber('114', context) +
                                    (context.locale.languageCode == 'ar'
                                        ? ' سورة'
                                        : ' Surahs'),
                                style: TextStyle(
                                  fontSize: FurqanType.label,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(FurqanRadius.md),
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(FurqanRadius.md),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.1)
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            color: isDark
                                ? Colors.white70
                                : Colors.grey.shade700,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Modern Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
                child: Builder(
                  builder: (context) {
                    final searchRadius = BorderRadius.circular(FurqanRadius.lg);
                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: searchRadius,
                        boxShadow: [
                          if (!isDark)
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                        ],
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : Colors.white,
                          borderRadius: searchRadius,
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: searchRadius,
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _searchQuery = value),
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white
                                  : FurqanColors.night,
                              fontSize: FurqanType.body,
                            ),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: searchRadius,
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: searchRadius,
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: searchRadius,
                                borderSide: BorderSide.none,
                              ),
                              hintText: 'reading_surah_selection_search_hint'
                                  .tr(),
                              hintStyle: TextStyle(
                                color: isDark
                                    ? Colors.grey.shade500
                                    : Colors.grey.shade600,
                                fontSize: 14,
                              ),
                              prefixIcon: Container(
                                padding: const EdgeInsets.all(FurqanSpace.md),
                                child: Icon(
                                  FlutterIslamicIcons.quran,
                                  color: _searchQuery.isNotEmpty
                                      ? FurqanColors.emeraldBright
                                      : isDark
                                      ? Colors.grey.shade500
                                      : Colors.grey.shade600,
                                  size: 20,
                                ),
                              ),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(10),
                                        onTap: () {
                                          _searchController.clear();
                                          setState(() => _searchQuery = '');
                                        },
                                        child: Container(
                                          margin: const EdgeInsets.all(FurqanSpace.sm),
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? Colors.white.withValues(
                                                    alpha: 0.1,
                                                  )
                                                : Colors.grey.shade100,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.close_rounded,
                                            color: isDark
                                                ? Colors.grey.shade400
                                                : Colors.grey.shade600,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    )
                                  : null,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              Divider(
                height: 1,
                thickness: 1,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade200,
              ),

              // Surah List
              Expanded(
                child: _filteredSurahs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    const Color(
                                      0xFF10B981,
                                    ).withValues(alpha: 0.1),
                                    const Color(
                                      0xFF059669,
                                    ).withValues(alpha: 0.05),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(
                                    0xFF10B981,
                                  ).withValues(alpha: 0.2),
                                ),
                              ),
                              child: Icon(
                                FlutterIslamicIcons.quran,
                                size: 48,
                                color: const Color(
                                  0xFF10B981,
                                ).withValues(alpha: 0.5),
                              ),
                            ),
                            const SizedBox(height: FurqanSpace.lg),
                            Text(
                              'reading_surah_selection_no_results'.tr(),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.grey.shade500
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : !isLandscape
                    ? ListView.separated(
                        padding: const EdgeInsets.all(FurqanSpace.lg),
                        itemCount: _filteredSurahs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: FurqanSpace.sm),
                        itemBuilder: (ctx, index) {
                          final surah = _filteredSurahs[index];
                          final surahNumber = widget.surahs.indexOf(surah) + 1;
                          final isCurrentSurah =
                              widget.currentSurahIndex == surahNumber;

                          return _buildSurahItem(
                            surah: surah,
                            surahNumber: surahNumber,
                            isCurrentSurah: isCurrentSurah,
                            isDark: isDark,
                            isLandscape: isLandscape,
                          );
                        },
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(FurqanSpace.lg),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              childAspectRatio: 2.5,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemCount: _filteredSurahs.length,
                        itemBuilder: (ctx, index) {
                          final surah = _filteredSurahs[index];
                          final surahNumber = widget.surahs.indexOf(surah) + 1;
                          final isCurrentSurah =
                              widget.currentSurahIndex == surahNumber;

                          return _buildSurahItem(
                            surah: surah,
                            surahNumber: surahNumber,
                            isCurrentSurah: isCurrentSurah,
                            isDark: isDark,
                            isLandscape: isLandscape,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSurahItem({
    required SurahMeta surah,
    required int surahNumber,
    required bool isCurrentSurah,
    required bool isDark,
    required bool isLandscape,
  }) {
    final isArabic = context.locale.languageCode == 'ar';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(FurqanRadius.lg),
        onTap: () => Navigator.pop(context, surahNumber),
        child: Container(
          padding: isLandscape
              ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
              : const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: isCurrentSurah
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      FurqanColors.emerald.withValues(alpha: 0.15),
                      FurqanColors.emeraldBright.withValues(alpha: 0.08),
                    ],
                  )
                : null,
            color: isCurrentSurah
                ? null
                : isDark
                ? Colors.white.withValues(alpha: 0.03)
                : Colors.white,
            borderRadius: BorderRadius.circular(FurqanRadius.lg),
            border: Border.all(
              color: isCurrentSurah
                  ? FurqanColors.emeraldBright
                  : isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.grey.shade200,
              width: isCurrentSurah ? 1.5 : 1,
            ),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Row(
            children: [
              // Surah number container (localized)
              Container(
                width: isLandscape ? 36 : 48,
                height: isLandscape ? 36 : 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isCurrentSurah
                        ? [FurqanColors.emerald, FurqanColors.emeraldBright]
                        : isDark
                        ? [
                            FurqanColors.emeraldBright.withValues(alpha: 0.2),
                            FurqanColors.emerald.withValues(alpha: 0.15),
                          ]
                        : [
                            FurqanColors.emeraldBright.withValues(alpha: 0.12),
                            FurqanColors.emerald.withValues(alpha: 0.08),
                          ],
                  ),
                  borderRadius: BorderRadius.circular(FurqanRadius.md),
                  boxShadow: isCurrentSurah
                      ? [
                          BoxShadow(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.3),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    _localizeNumber('$surahNumber', context),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: isLandscape ? 12 : 16,
                      color: isCurrentSurah
                          ? Colors.white
                          : isDark
                          ? const Color(0xFF6EE7B7)
                          : FurqanColors.emeraldInk,
                      height: 1,
                    ),
                  ),
                ),
              ),
              SizedBox(width: isLandscape ? 10 : 12),

              // Surah Info
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            surah.title,
                            textDirection: TextDirection.ltr,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: isLandscape ? 12 : 16,
                              color: isDark
                                  ? Colors.white
                                  : FurqanColors.night,
                              height: isLandscape ? 1.05 : 1.2,
                            ),
                          ),
                        ),
                        if (isCurrentSurah) ...[
                          SizedBox(width: isLandscape ? 4 : 6),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isLandscape ? 5 : 6,
                              vertical: isLandscape ? 2 : 3,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [FurqanColors.emerald, FurqanColors.emeraldBright],
                              ),
                              borderRadius: BorderRadius.circular(FurqanRadius.sm),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF10B981,
                                  ).withValues(alpha: 0.3),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.bookmark,
                                  size: 9,
                                  color: Colors.white,
                                ),
                                if (!isLandscape) ...[
                                  const SizedBox(width: 3),
                                  Text(
                                    'reading_surah_selection_current'.tr(),
                                    style: const TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      height: 1,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (!isLandscape) const SizedBox(height: FurqanSpace.xs),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            isArabic
                                ? (surah.place == 'Mecca'
                                          ? 'search_meccan'
                                          : 'search_medinan')
                                      .tr()
                                : surah.titleEn,
                            style: TextStyle(
                              fontSize: isLandscape ? 9 : 12,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                              height: isLandscape ? 1.05 : 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 3,
                          height: 3,
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.grey.shade600
                                : Colors.grey.shade400,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${isArabic ? 'سورة' : 'Surah'} ${_localizeNumber('$surahNumber', context)}',
                          style: TextStyle(
                            fontSize: isLandscape ? 9 : 11,
                            color: isDark
                                ? Colors.grey.shade500
                                : Colors.grey.shade600,
                            height: isLandscape ? 1.05 : 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (!isLandscape || MediaQuery.of(context).size.width > 800) ...[
                const SizedBox(width: FurqanSpace.sm),
                // Arabic Name with decorative container
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        FurqanColors.emeraldBright.withValues(alpha: 0.08),
                        FurqanColors.emerald.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: FurqanColors.emeraldBright.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Text(
                    surah.titleAr,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isCurrentSurah
                          ? FurqanColors.emerald
                          : FurqanColors.emeraldBright,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
