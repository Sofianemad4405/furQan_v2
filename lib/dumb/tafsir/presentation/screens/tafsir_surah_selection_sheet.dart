import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/tafsir/domain/models/tafsir_models.dart';
import 'package:furqan/features/tafsir/presentation/screens/tafsir_audio_list_page.dart';
import 'package:gap/gap.dart';

class TafsirSurahSelectionSheet extends StatefulWidget {
  final TafsirCollection collection;
  final List<GroupedSurahTafsir> groupedSurahs;

  const TafsirSurahSelectionSheet({
    super.key,
    required this.collection,
    required this.groupedSurahs,
  });

  @override
  State<TafsirSurahSelectionSheet> createState() =>
      _TafsirSurahSelectionSheetState();
}

class _TafsirSurahSelectionSheetState extends State<TafsirSurahSelectionSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<GroupedSurahTafsir> _filteredSurahs = [];

  @override
  void initState() {
    super.initState();
    _filteredSurahs = widget.groupedSurahs;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filteredSurahs = widget.groupedSurahs;
      } else {
        _filteredSurahs = widget.groupedSurahs.where((surah) {
          final nameMatch = surah.suraName.toLowerCase().contains(query);
          final arabicMatch = surah.suraNameArabic.contains(query);
          final numberMatch = surah.suraId.toString() == query;
          return nameMatch || arabicMatch || numberMatch;
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;

    // Adaptive values for landscape
    final sheetHeight = isLandscape ? size.height * 0.95 : size.height * 0.8;
    final gridColumns = isLandscape ? 4 : 2;
    final childAspectRatio = isLandscape ? 1.3 : 1.1;
    final headerPadding = isLandscape ? 16.0 : 24.0;
    final titleFontSize = isLandscape ? 20.0 : 24.0;
    final searchHeight = isLandscape ? 44.0 : 48.0;

    return Container(
      height: sheetHeight,
      constraints: BoxConstraints(
        maxWidth: isLandscape ? 900 : double.infinity,
      ),
      padding: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.black12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Gap(isLandscape ? 12 : 24),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: headerPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'tafsir_select_surah'.tr(),
                  style: TextStyle(
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Gap(isLandscape ? 8 : 16),
          // Search field
          Padding(
            padding: EdgeInsets.symmetric(horizontal: headerPadding),
            child: SizedBox(
              height: searchHeight,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'search_surah'.tr(),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: isDark ? Colors.white54 : Colors.black45,
                    size: isLandscape ? 20 : 24,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                          },
                          icon: Icon(
                            Icons.clear_rounded,
                            color: isDark ? Colors.white54 : Colors.black45,
                            size: isLandscape ? 18 : 20,
                          ),
                        )
                      : null,
                  filled: true,
                  fillColor: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.black.withValues(alpha: 0.03),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: isLandscape ? 10 : 14,
                  ),
                ),
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: isLandscape ? 14 : 16,
                ),
              ),
            ),
          ),
          Gap(isLandscape ? 8 : 16),
          Expanded(
            child: _filteredSurahs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: isLandscape ? 48 : 64,
                          color: isDark ? Colors.white24 : Colors.black26,
                        ),
                        Gap(isLandscape ? 8 : 16),
                        Text(
                          'search_no_results'.tr(),
                          style: TextStyle(
                            fontSize: isLandscape ? 14 : 16,
                            color: isDark ? Colors.white54 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: EdgeInsets.all(headerPadding),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridColumns,
                      crossAxisSpacing: isLandscape ? 12 : 16,
                      mainAxisSpacing: isLandscape ? 12 : 16,
                      childAspectRatio: childAspectRatio,
                    ),
                    itemCount: _filteredSurahs.length,
                    itemBuilder: (context, index) {
                      final item = _filteredSurahs[index];
                      return _buildSurahCard(
                        context,
                        item,
                        isDark,
                        isLandscape,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSurahCard(
    BuildContext context,
    GroupedSurahTafsir item,
    bool isDark,
    bool isLandscape,
  ) {
    // Compact sizes for landscape
    final borderRadius = isLandscape ? 16.0 : 24.0;
    final padding = isLandscape ? 12.0 : 16.0;
    final arabicFontSize = isLandscape ? 16.0 : 20.0;
    final englishFontSize = isLandscape ? 12.0 : 14.0;
    final badgeFontSize = isLandscape ? 9.0 : 10.0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TafsirAudioListPage(groupedSurah: item),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.05),
          ),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        padding: EdgeInsets.all(padding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              item.suraNameArabic,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: arabicFontSize,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF059669),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Gap(isLandscape ? 2 : 4),
            Text(
              item.suraName,
              style: TextStyle(
                fontSize: englishFontSize,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? Colors.white70
                    : Colors.black.withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Gap(isLandscape ? 4 : 8),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isLandscape ? 8 : 10,
                vertical: isLandscape ? 3 : 4,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF059669).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'tafsir_audios_count'.tr(args: [item.count.toString()]),
                style: TextStyle(
                  fontSize: badgeFontSize,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF059669),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
