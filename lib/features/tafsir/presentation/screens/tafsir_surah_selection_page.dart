import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:gap/gap.dart';

import '../../domain/models/tafsir_models.dart';
import 'tafsir_audio_list_page.dart';

class TafsirSurahSelectionPage extends StatefulWidget {
  final TafsirCollection collection;
  final List<GroupedSurahTafsir> groupedSurahs;

  const TafsirSurahSelectionPage({
    super.key,
    required this.collection,
    required this.groupedSurahs,
  });

  @override
  State<TafsirSurahSelectionPage> createState() =>
      _TafsirSurahSelectionPageState();
}

class _TafsirSurahSelectionPageState extends State<TafsirSurahSelectionPage> {
  final TextEditingController _searchController = TextEditingController();
  List<GroupedSurahTafsir> _filteredSurahs = [];
  bool _isGridView = false;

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
    final isArabic = context.locale.languageCode == 'ar';
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;

    return Scaffold(
      backgroundColor: isDark
          ? FurqanColors.night
          : const Color(0xFFF8FAFC),
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(
          'tafsir_browse_surahs'.tr(),
          style: TextStyle(
            fontFamily: isArabic ? FurqanType.arabicFamily : null,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          // View toggle button
          IconButton(
            onPressed: () => setState(() => _isGridView = !_isGridView),
            icon: Icon(
              _isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            tooltip: _isGridView
                ? 'tafsir_list_view'.tr()
                : 'tafsir_grid_view'.tr(),
          ),
          const Gap(FurqanSpace.sm),
        ],
      ),
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          // Search bar
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isLandscape ? 32 : 20,
                vertical: 12,
              ),
              child: _buildSearchBar(isDark, isArabic),
            ),
          ),

          // Results count
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isLandscape ? 32 : 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _filteredSurahs.length == 1
                        ? 'tafsir_available_surah_single'.tr()
                        : 'tafsir_available_surahs'.tr(
                            namedArgs: {
                              'count': _filteredSurahs.length.toString(),
                            },
                          ),
                    style: TextStyle(
                      fontSize: FurqanType.label,
                      fontWeight: FontWeight.w500,
                      fontFamily: isArabic ? FurqanType.arabicFamily : null,
                      color: isDark ? Colors.white38 : Colors.black45,
                    ),
                  ),
                  Text(
                    'tafsir_source'.tr(),
                    style: TextStyle(
                      fontSize: FurqanType.caption,
                      fontFamily: isArabic ? FurqanType.arabicFamily : null,
                      color: FurqanColors.emerald,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: Gap(FurqanSpace.md)),

          // Content
          if (_filteredSurahs.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildEmptyState(isDark, isArabic),
            )
          else if (_isGridView)
            _buildSliverGrid(isDark, isLandscape)
          else
            _buildSliverList(isDark, isLandscape),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark, bool isArabic) {
    return SizedBox(
      height: 52,
      child: TextField(
        controller: _searchController,
        textDirection: isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
        decoration: InputDecoration(
          hintText: 'search_surah'.tr(),
          hintStyle: TextStyle(
            color: isDark ? Colors.white38 : Colors.black38,
            fontSize: 14,
            fontFamily: isArabic ? FurqanType.arabicFamily : null,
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
            vertical: 14,
          ),
        ),
        style: TextStyle(
          color: isDark ? Colors.white : Colors.black87,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          fontFamily: isArabic ? FurqanType.arabicFamily : null,
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark, bool isArabic) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: isDark ? Colors.white10 : Colors.black12,
          ),
          const Gap(FurqanSpace.lg),
          Text(
            'search_no_results'.tr(),
            style: TextStyle(
              fontSize: FurqanType.body,
              fontWeight: FontWeight.w500,
              fontFamily: isArabic ? FurqanType.arabicFamily : null,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverList(bool isDark, bool isLandscape) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(
        horizontal: isLandscape ? 32 : 20,
        vertical: 8,
      ),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final item = _filteredSurahs[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildSurahListTile(context, item, isDark),
          );
        }, childCount: _filteredSurahs.length),
      ),
    );
  }

  Widget _buildSliverGrid(bool isDark, bool isLandscape) {
    final crossAxisCount = isLandscape ? 5 : 2;

    return SliverPadding(
      padding: EdgeInsets.symmetric(
        horizontal: isLandscape ? 32 : 20,
        vertical: 8,
      ),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: isLandscape ? 8 : 12,
          crossAxisSpacing: isLandscape ? 8 : 12,
          childAspectRatio: isLandscape ? 1.6 : 1.2,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final item = _filteredSurahs[index];
          return _buildSurahGridCard(context, item, isDark, isLandscape);
        }, childCount: _filteredSurahs.length),
      ),
    );
  }

  Widget _buildSurahListTile(
    BuildContext context,
    GroupedSurahTafsir item,
    bool isDark,
  ) {
    return GestureDetector(
      onTap: () => _navigateToAudioList(context, item),
      child: Container(
        padding: const EdgeInsets.all(FurqanSpace.lg),
        decoration: BoxDecoration(
          color: isDark ? FurqanColors.nightRaised : Colors.white,
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : FurqanColors.hairline,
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
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                item.suraId.toString(),
                style: TextStyle(
                  fontSize: FurqanType.body,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white70 : FurqanColors.inkSubtle,
                ),
              ),
            ),
            const Gap(FurqanSpace.lg),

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
                      color: isDark ? Colors.white : FurqanColors.night,
                    ),
                  ),
                  const Gap(FurqanSpace.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.audiotrack_rounded,
                        size: 13,
                        color: isDark
                            ? FurqanColors.emeraldBright
                            : FurqanColors.emerald,
                      ),
                      const Gap(6),
                      Text(
                        'tafsir_audios_count'.tr(args: [item.count.toString()]),
                        style: TextStyle(
                          fontSize: FurqanType.caption,
                          color: isDark
                              ? Colors.white54
                              : FurqanColors.inkSubtle,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Arabic Name
            Text(
              item.suraNameArabic,
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.2,
                color: FurqanColors.emeraldBright,
              ),
            ),
            const Gap(FurqanSpace.sm),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahGridCard(
    BuildContext context,
    GroupedSurahTafsir item,
    bool isDark,
    bool isLandscape,
  ) {
    return GestureDetector(
      onTap: () => _navigateToAudioList(context, item),
      child: Container(
        padding: EdgeInsets.all(isLandscape ? 10 : 16),
        decoration: BoxDecoration(
          color: isDark ? FurqanColors.nightRaised : Colors.white,
          borderRadius: BorderRadius.circular(isLandscape ? 12 : 16),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : FurqanColors.hairline,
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Arabic Name (prominent)
            Flexible(
              child: Text(
                item.suraNameArabic,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: isLandscape ? 20 : 28,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                  color: FurqanColors.emeraldBright,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Gap(isLandscape ? 4 : 8),
            // English Name
            Flexible(
              child: Text(
                item.suraName,
                style: TextStyle(
                  fontSize: isLandscape ? 11 : 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : FurqanColors.night,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Gap(isLandscape ? 2 : 4),
            // Audio count badge
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isLandscape ? 6 : 8,
                vertical: isLandscape ? 2 : 4,
              ),
              decoration: BoxDecoration(
                color: FurqanColors.emerald.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(FurqanRadius.sm),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.audiotrack_rounded,
                    size: isLandscape ? 10 : 12,
                    color: FurqanColors.emerald,
                  ),
                  Gap(isLandscape ? 2 : 4),
                  Text(
                    item.count.toString(),
                    style: TextStyle(
                      fontSize: isLandscape ? 9 : 11,
                      fontWeight: FontWeight.bold,
                      color: FurqanColors.emerald,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToAudioList(BuildContext context, GroupedSurahTafsir item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TafsirAudioListPage(groupedSurah: item),
      ),
    );
  }
}
