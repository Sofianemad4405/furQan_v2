import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../domain/models/tafsir_models.dart';
import 'tafsir_audio_list_page.dart';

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

    // Calculate height: Taller in landscape to utilize screen real estate effectively
    final sheetHeight = isLandscape ? size.height * 0.9 : size.height * 0.85;

    return Container(
      height: sheetHeight,
      // In landscape, we constrain width to prevent it from looking too wide on tablets/desktop
      // and center it like a modal dialog.
      width: isLandscape ? size.width * 0.85 : double.infinity,
      constraints: const BoxConstraints(maxWidth: 1000),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Drag Handle (Visible in Portrait, subtle in Landscape)
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          Expanded(
            child: isLandscape
                ? _buildLandscapeLayout(context, isDark)
                : _buildPortraitLayout(context, isDark),
          ),
        ],
      ),
    );
  }

  // --- Layouts ---

  Widget _buildPortraitLayout(BuildContext context, bool isDark) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderRow(context),
              const Gap(16),
              _buildSearchBar(isDark),
              const Gap(16),
            ],
          ),
        ),
        Expanded(child: _buildSurahsGrid(isDark)),
      ],
    );
  }

  Widget _buildLandscapeLayout(BuildContext context, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Panel: Header & Search (Fixed Width)
        Container(
          width: 320,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(
                color: isDark
                    ? Colors.white10
                    : Colors.black.withValues(alpha: 0.05),
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderRow(context),
              const Gap(24),
              _buildSearchBar(isDark),
              const Gap(16),
              // Optional Summary Text for Landscape
              Text(
                '${_filteredSurahs.length} ${_filteredSurahs.length == 1 ? 'Surah' : 'Surahs'} Available',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white38 : Colors.black45,
                ),
              ),
              const Spacer(),
            ],
          ),
        ),

        // Right Panel: Grid Content
        Expanded(
          child: _buildSurahsGrid(isDark, padding: const EdgeInsets.all(24)),
        ),
      ],
    );
  }

  // --- Components ---

  Widget _buildHeaderRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'tafsir_select_surah'.tr(),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              // const Gap(4),
              // Text(
              //   widget
              //       .collection
              //       .name, // Displaying collection name helps context
              //   style: const TextStyle(
              //     fontSize: 33,
              //     color: Color(0xFF059669), // Emerald Green
              //     fontWeight: FontWeight.w600,
              //   ),
              //   maxLines: 1,
              //   overflow: TextOverflow.ellipsis,
              // ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.03),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.close_rounded, size: 20),
        ),
      ],
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'search_surah'.tr(),
          hintStyle: TextStyle(
            color: isDark ? Colors.white38 : Colors.black38,
            fontSize: 14,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: isDark ? Colors.white54 : Colors.black45,
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: () => _searchController.clear(),
                  icon: Icon(
                    Icons.clear_rounded,
                    color: isDark ? Colors.white54 : Colors.black45,
                    size: 18,
                  ),
                )
              : null,
          filled: true,
          fillColor: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.04),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12, // Vertically centered
          ),
        ),
        style: TextStyle(
          color: isDark ? Colors.white : Colors.black87,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildSurahsGrid(bool isDark, {EdgeInsetsGeometry? padding}) {
    if (_filteredSurahs.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 56,
              color: isDark ? Colors.white10 : Colors.black12,
            ),
            const Gap(16),
            Text(
              'search_no_results'.tr(),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ),
          ],
        ),
      );
    }

    // LIST LAYOUT
    return ListView.builder(
      padding: padding ?? const EdgeInsets.fromLTRB(24, 0, 24, 24),
      itemCount: _filteredSurahs.length,
      itemBuilder: (context, index) {
        final item = _filteredSurahs[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildSurahListTile(context, item, isDark),
        );
      },
    );
  }

  Widget _buildSurahListTile(
    BuildContext context,
    GroupedSurahTafsir item,
    bool isDark,
  ) {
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFFE2E8F0),
          ),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Number container
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : const Color(0xFFF1F5F9),
                // image: const DecorationImage(
                //   image: AssetImage('assets/images/surah_border.png'),
                //   fit: BoxFit.contain,
                //   opacity: 0.4,
                // ),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                item.suraId.toString(),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white70 : const Color(0xFF64748B),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Name Section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.suraName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.audiotrack_rounded,
                        size: 13,
                        color: isDark
                            ? const Color(0xFF10B981)
                            : const Color(0xFF059669),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'tafsir_audios_count'.tr(args: [item.count.toString()]),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? Colors.white54
                              : const Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Arabic Name (big)
            Text(
              item.suraNameArabic,
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.2,
                color: Color(0xFF10B981),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
