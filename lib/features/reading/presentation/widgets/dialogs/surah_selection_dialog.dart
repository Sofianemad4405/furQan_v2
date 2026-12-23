import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/presentation/screens/mode_selection.dart';

class SurahSelectionDialog extends StatefulWidget {
  const SurahSelectionDialog({super.key, required this.surahs});
  final List<SurahMeta> surahs;

  @override
  State<SurahSelectionDialog> createState() => _SurahSelectionDialogState();
}

class _SurahSelectionDialogState extends State<SurahSelectionDialog> {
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


  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenSize = MediaQuery.of(context).size;
    final isLandscape = screenSize.width > screenSize.height;

    // In landscape, use smaller horizontal insets to allow wider dialog
    final horizontalInset = isLandscape
        ? (screenSize.width * 0.05).clamp(20.0, 80.0)
        : 20.0;
    final verticalInset = isLandscape ? 8.0 : 40.0;

    return Dialog(
      backgroundColor: isDark ? FurqanColors.nightRaised : Colors.white,
      insetPadding: EdgeInsets.symmetric(
        horizontal: horizontalInset,
        vertical: verticalInset,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(FurqanRadius.lg)),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: isLandscape
              ? screenSize.height * 0.92
              : screenSize.height * 0.6,
          maxWidth: isLandscape ? 1000 : 500, // Wider width in landscape
        ),
        decoration: BoxDecoration(
          color: isDark ? FurqanColors.nightRaised : Colors.white,
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Column(
          children: [
            // Header with close button
            Padding(
              padding: EdgeInsets.fromLTRB(
                isLandscape ? 14 : 24,
                isLandscape ? 10 : 20,
                isLandscape ? 10 : 16,
                isLandscape ? 6 : 16,
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(isLandscape ? 7 : 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [FurqanColors.emerald, FurqanColors.emeraldBright],
                      ),
                      borderRadius: BorderRadius.circular(FurqanRadius.md),

                      boxShadow: [
                        BoxShadow(
                          color: FurqanColors.emerald.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.menu_book_rounded,
                      color: Colors.white,
                      size: isLandscape ? 18 : 24,
                    ),
                  ),
                  SizedBox(width: isLandscape ? 8 : 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "reading_select_surah".tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isLandscape ? 16 : 22,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? Colors.white
                                : FurqanColors.night,
                          ),
                        ),
                        Text(
                          "reading_surahs_available".tr(
                            args: [widget.surahs.length.toString()],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isLandscape ? 10 : 13,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(FurqanRadius.md),
                    ),
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close_rounded,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isLandscape ? 14 : 24),
              child: Builder(
                builder: (context) {
                  final searchRadius = BorderRadius.circular(FurqanRadius.md);
                  return Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.grey.shade100,
                      borderRadius: searchRadius,
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.grey.shade300,
                      ),
                    ),
                    alignment: Alignment.center,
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
                          fontSize: 14,
                        ),
                        textAlignVertical: TextAlignVertical.center,
                        decoration: InputDecoration(
                          isDense: true,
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
                          hintText: 'reading_search_surah_hint'.tr(),
                          hintStyle: TextStyle(
                            color: isDark
                                ? Colors.grey.shade500
                                : Colors.grey.shade600,
                            fontSize: 14,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: isDark
                                ? Colors.grey.shade500
                                : Colors.grey.shade600,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.clear_rounded,
                                    size: 18,
                                    color: isDark
                                        ? Colors.grey.shade500
                                        : Colors.grey.shade600,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: isLandscape ? 4 : 16),

            // Divider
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
                          Icon(
                            Icons.search_off_rounded,
                            size: 64,
                            color: isDark
                                ? Colors.grey.shade700
                                : Colors.grey.shade400,
                          ),
                          const SizedBox(height: FurqanSpace.lg),
                          Text(
                            'reading_no_surahs_found'.tr(),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.grey.shade500
                                  : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: FurqanSpace.sm),
                          Text(
                            'reading_try_different_search_term'.tr(),
                            style: TextStyle(
                              fontSize: FurqanType.label,
                              color: isDark
                                  ? Colors.grey.shade600
                                  : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : isLandscape
                  ? GridView.builder(
                      padding: const EdgeInsets.all(FurqanSpace.lg),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 2.8,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                      itemCount: _filteredSurahs.length,
                      itemBuilder: (ctx, index) {
                        return _buildSurahItem(
                          _filteredSurahs[index],
                          index,
                          isDark,
                        );
                      },
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(FurqanSpace.lg),
                      itemCount: _filteredSurahs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: FurqanSpace.sm),
                      itemBuilder: (ctx, index) {
                        return _buildSurahItem(
                          _filteredSurahs[index],
                          index,
                          isDark,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahItem(SurahMeta surah, int index, bool isDark) {
    final surahNumber = widget.surahs.indexOf(surah) + 1;
    final isArabic = context.locale.languageCode == 'ar';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ModeSelectionScreen(
                surahNumber: surahNumber,
                surahName: surah.title,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(FurqanSpace.md),
          decoration: BoxDecoration(
            gradient: isDark
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.06),
                      Colors.white.withValues(alpha: 0.02),
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, Colors.grey.shade50],
                  ),
            borderRadius: BorderRadius.circular(FurqanRadius.md),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.grey.shade200,
            ),
          ),
          child: Row(
            children: [
              // Surah Number
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            FurqanColors.emerald.withValues(alpha: 0.2),
                            FurqanColors.emeraldBright.withValues(alpha: 0.1),
                          ]
                        : [
                            FurqanColors.emeraldBright.withValues(alpha: 0.15),
                            FurqanColors.emerald.withValues(alpha: 0.08),
                          ],
                  ),
                  borderRadius: BorderRadius.circular(FurqanRadius.sm),
                  border: Border.all(
                    color: FurqanColors.emeraldBright.withValues(alpha: 0.3),
                  ),
                ),
                child: Center(
                  child: Text(
                    "$surahNumber",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: FurqanColors.emerald,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: FurqanSpace.md),

              // Surah Info - Locale-aware layout
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Primary name based on locale
                    Text(
                      isArabic ? surah.titleAr : surah.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: isArabic ? 17 : 15,
                        fontFamily: isArabic ? 'Amiri' : null,
                        color: isDark ? Colors.white : FurqanColors.night,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: FurqanSpace.xxs),
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              isArabic
                                  ? (surah.place == 'Mecca'
                                            ? 'search_meccan'
                                            : 'search_medinan')
                                        .tr()
                                  : surah.titleEn,
                              textDirection: isArabic
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                              style: TextStyle(
                                fontSize: 10,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ),
                        const SizedBox(width: FurqanSpace.xs),
                        Icon(
                          Icons.circle,
                          size: 3,
                          color: isDark
                              ? Colors.grey.shade600
                              : Colors.grey.shade400,
                        ),
                        const SizedBox(width: FurqanSpace.xs),
                        Text(
                          "reading_ayah_count".tr(
                            namedArgs: {'count': surah.count.toString()},
                          ),
                          style: TextStyle(
                            fontSize: 10,
                            fontFamily: isArabic
                                ? FurqanType.arabicFamily
                                : null,
                            color: isDark
                                ? Colors.grey.shade500
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Secondary name on the right - locale-aware
              Text(
                isArabic ? surah.title : surah.titleAr,
                textDirection: isArabic ? TextDirection.ltr : TextDirection.rtl,
                style: TextStyle(
                  fontFamily: isArabic ? null : 'Amiri',
                  fontSize: isArabic ? 13 : 18,
                  fontWeight: FontWeight.w600,
                  color: FurqanColors.emeraldBright,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
