import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:lottie/lottie.dart';
import 'package:furqan/features/search/presentation/cubit/search_cubit.dart';
import 'package:furqan/features/search/presentation/widgets/search_result_card.dart';
import 'package:furqan/features/reading/presentation/screens/mode_selection.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'dart:developer' as logger;

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounce;
  bool _exactSearch = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    _searchFocusNode.addListener(() {
      if (!_searchFocusNode.hasFocus) {
        // Keyboard closed
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _searchFocusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      final state = context.read<SearchCubit>().state;
      if (state is SearchSuccess && state.hasMore) {
        logger.log(
          '📜 Triggering loadMore - current: ${state.results.length}/${state.totalCount}',
        );
        context.read<SearchCubit>().loadMore();
      }
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (query.trim().isEmpty) {
        context.read<SearchCubit>().clearSearch();
      } else if (query.trim().length >= 2) {
        context.read<SearchCubit>().search(
          query.trim(),
          exactSearch: _exactSearch,
        );
      }
    });

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    const Color(0xFF0F172A),
                    const Color(0xFF1E293B),
                    const Color(0xFF0F172A),
                  ]
                : [
                    const Color(0xFFF8FAFC),
                    const Color(0xFFE2E8F0),
                    const Color(0xFFF1F5F9),
                  ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            const AnimatedBackground(),
            SafeArea(
              child: GestureDetector(
                onTap: () => _searchFocusNode.unfocus(),
                child: isLandscape
                    ? _buildLandscapeLayout(isDark, isArabic, responsive)
                    : _buildPortraitLayout(isDark, isArabic, responsive),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Portrait layout - vertical column with bottom padding for nav
  Widget _buildPortraitLayout(
    bool isDark,
    bool isArabic,
    Responsive responsive,
  ) {
    return Column(
      children: [
        _buildHeader(isDark, isArabic, responsive, false),
        _buildSearchBar(isDark, isArabic, responsive, false),
        SizedBox(height: responsive.sp(12)),
        _buildExactSearchToggle(isDark, isArabic, responsive, false),
        SizedBox(height: responsive.sp(8)),
        Expanded(
          child: _buildResultsContent(isDark, isArabic, responsive, false),
        ),
        SizedBox(height: responsive.sp(70)),
      ],
    );
  }

  /// Landscape layout - compact header with single row for search+toggle
  Widget _buildLandscapeLayout(
    bool isDark,
    bool isArabic,
    Responsive responsive,
  ) {
    return Column(
      children: [
        // Compact header row with search bar and toggle
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
          child: Row(
            children: [
              // Title (compact)
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'search_title'.tr(),
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'search_subtitle'.tr(),
                      style: TextStyle(
                        fontSize: 10.0,
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.6)
                            : Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Search bar (takes most space)
              Expanded(
                flex: 3,
                child: _buildCompactSearchBar(isDark, isArabic, responsive),
              ),
              const SizedBox(width: 8),
              // Exact search toggle (compact)
              _buildCompactExactSearchToggle(isDark, isArabic),
            ],
          ),
        ),
        // Results
        Expanded(
          child: _buildResultsContent(isDark, isArabic, responsive, true),
        ),
      ],
    );
  }

  /// Compact search bar for landscape
  Widget _buildCompactSearchBar(
    bool isDark,
    bool isArabic,
    Responsive responsive,
  ) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF1E293B), const Color(0xFF334155)]
              : [Colors.white, Colors.grey.shade50],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : const Color(0xFF10B981).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 10),
          const Icon(Icons.search_rounded, color: Color(0xFF10B981), size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _searchFocusNode.unfocus(),
              style: TextStyle(
                fontSize: 12,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                focusedBorder: InputBorder.none,
                filled: false,
                hintText: 'search_hint'.tr(),
                hintStyle: TextStyle(
                  fontSize: 12,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.4)
                      : Colors.grey.shade500,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                isDense: true,
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchController.clear();
                context.read<SearchCubit>().clearSearch();
                setState(() {});
              },
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  Icons.close_rounded,
                  color: isDark ? Colors.white60 : Colors.grey.shade600,
                  size: 14,
                ),
              ),
            )
          else
            const SizedBox(width: 10),
        ],
      ),
    );
  }

  /// Compact exact search toggle for landscape
  Widget _buildCompactExactSearchToggle(bool isDark, bool isArabic) {
    return GestureDetector(
      onTap: () {
        setState(() => _exactSearch = !_exactSearch);
        final query = _searchController.text.trim();
        if (query.isNotEmpty && query.length >= 2) {
          context.read<SearchCubit>().search(query, exactSearch: _exactSearch);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          gradient: _exactSearch
              ? const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                )
              : null,
          color: _exactSearch
              ? null
              : (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _exactSearch
                ? Colors.transparent
                : (isDark
                      ? Colors.white.withValues(alpha: 0.15)
                      : const Color(0xFF10B981).withValues(alpha: 0.3)),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _exactSearch ? Icons.check_circle_rounded : Icons.circle_outlined,
              size: 12,
              color: _exactSearch
                  ? Colors.white
                  : (isDark ? Colors.white60 : const Color(0xFF10B981)),
            ),
            const SizedBox(width: 4),
            Text(
              'search_exact_match'.tr(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: _exactSearch
                    ? Colors.white
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.8)
                          : const Color(0xFF0F172A)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Results content shared between layouts
  Widget _buildResultsContent(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) {
        if (state is SearchInitial) {
          return _buildEmptyState(isDark, isArabic, responsive, isLandscape);
        } else if (state is SearchLoading) {
          return _buildLoadingState(isDark, responsive, isLandscape);
        } else if (state is SearchSuccess || state is SearchLoadingMore) {
          final results = state is SearchSuccess
              ? state.results
              : (state as SearchLoadingMore).currentResults;
          return _buildResultsList(
            results,
            state is SearchLoadingMore,
            isDark,
            isArabic,
            responsive,
            isLandscape,
          );
        } else if (state is SearchEmpty) {
          return _buildNoResultsState(
            isDark,
            isArabic,
            state.keyword,
            responsive,
            isLandscape,
          );
        } else if (state is SearchError) {
          return _buildErrorState(
            isDark,
            isArabic,
            state.message,
            state.isNetworkError,
            responsive,
            isLandscape,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildHeader(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    // Fixed smaller values in landscape
    final horizontalPadding = isLandscape ? 16.0 : responsive.sp(24);
    final topPadding = isLandscape ? 8.0 : responsive.sp(16);
    final bottomPadding = isLandscape ? 4.0 : responsive.sp(8);
    final titleSize = isLandscape ? 18.0 : responsive.fontSize(24);
    final subtitleSize = isLandscape ? 10.0 : responsive.fontSize(12);

    return Container(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        topPadding,
        horizontalPadding,
        bottomPadding,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'search_title'.tr(),
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.bold,
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: isLandscape ? 2.0 : responsive.sp(4)),
                Text(
                  'search_subtitle'.tr(),
                  style: TextStyle(
                    fontSize: subtitleSize,
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.6)
                        : Colors.grey.shade600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    // Fixed smaller values in landscape
    final horizontalPadding = isLandscape ? 16.0 : responsive.sp(24);
    final iconSize = isLandscape ? 18.0 : responsive.iconSize(22);
    final fontSize = isLandscape ? 13.0 : responsive.fontSize(15);
    final verticalPadding = isLandscape ? 10.0 : responsive.sp(16);
    final borderRadius = isLandscape ? 16.0 : responsive.radius(20);
    final innerSpacing = isLandscape ? 10.0 : responsive.sp(12);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF1E293B), const Color(0xFF334155)]
                : [Colors.white, Colors.grey.shade50],
          ),
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : const Color(0xFF10B981).withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            SizedBox(width: innerSpacing),
            // Search icon
            Icon(
              Icons.search_rounded,
              color: const Color(0xFF10B981),
              size: iconSize,
            ),
            SizedBox(width: innerSpacing),
            Expanded(
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _searchFocusNode.unfocus(),
                style: TextStyle(
                  fontSize: fontSize,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  focusedBorder: InputBorder.none,
                  filled: false,
                  hintText: 'search_hint'.tr(),
                  hintStyle: TextStyle(
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.4)
                        : Colors.grey.shade500,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: verticalPadding,
                  ),
                ),
              ),
            ),
            if (_searchController.text.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchController.clear();
                  context.read<SearchCubit>().clearSearch();
                  setState(() {});
                },
                child: Container(
                  padding: EdgeInsets.all(isLandscape ? 6.0 : responsive.sp(8)),
                  margin: EdgeInsets.only(
                    right: isLandscape ? 6.0 : responsive.sp(8),
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    color: isDark ? Colors.white60 : Colors.grey.shade600,
                    size: isLandscape ? 16.0 : responsive.iconSize(18),
                  ),
                ),
              )
            else
              SizedBox(width: innerSpacing),
          ],
        ),
      ),
    );
  }

  Widget _buildExactSearchToggle(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    // Fixed smaller values in landscape
    final horizontalPadding = isLandscape ? 16.0 : responsive.sp(24);
    final buttonPaddingH = isLandscape ? 12.0 : responsive.sp(16);
    final buttonPaddingV = isLandscape ? 8.0 : responsive.sp(10);
    final borderRadius = isLandscape ? 20.0 : responsive.radius(25);
    final iconSize = isLandscape ? 14.0 : responsive.iconSize(18);
    final fontSize = isLandscape ? 11.0 : responsive.fontSize(13);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: () {
              setState(() => _exactSearch = !_exactSearch);
              final query = _searchController.text.trim();
              if (query.isNotEmpty && query.length >= 2) {
                context.read<SearchCubit>().search(
                  query,
                  exactSearch: _exactSearch,
                );
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: buttonPaddingH,
                vertical: buttonPaddingV,
              ),
              decoration: BoxDecoration(
                gradient: _exactSearch
                    ? const LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF059669)],
                      )
                    : null,
                color: _exactSearch
                    ? null
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.white),
                borderRadius: BorderRadius.circular(borderRadius),
                border: Border.all(
                  color: _exactSearch
                      ? Colors.transparent
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.15)
                            : const Color(0xFF10B981).withValues(alpha: 0.3)),
                  width: 1.5,
                ),
                boxShadow: _exactSearch
                    ? [
                        BoxShadow(
                          color: const Color(0xFF10B981).withValues(alpha: 0.4),
                          blurRadius: isLandscape ? 8.0 : responsive.sp(12),
                          offset: Offset(
                            0,
                            isLandscape ? 2.0 : responsive.sp(4),
                          ),
                        ),
                      ]
                    : null,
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
                      _exactSearch
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      key: ValueKey(_exactSearch),
                      size: iconSize,
                      color: _exactSearch
                          ? Colors.white
                          : (isDark ? Colors.white60 : const Color(0xFF10B981)),
                    ),
                  ),
                  SizedBox(width: isLandscape ? 6.0 : responsive.sp(8)),
                  Text(
                    'search_exact_match'.tr(),
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      color: _exactSearch
                          ? Colors.white
                          : (isDark
                                ? Colors.white.withValues(alpha: 0.8)
                                : const Color(0xFF0F172A)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(
    bool isDark,
    Responsive responsive,
    bool isLandscape,
  ) {
    // Fixed smaller values in landscape
    final lottieSize = isLandscape ? 60.0 : responsive.sp(100);
    final spacing = isLandscape ? 12.0 : responsive.sp(24);
    final fontSize = isLandscape ? 12.0 : responsive.fontSize(16);

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: lottieSize,
              height: lottieSize,
              child: Lottie.asset('assets/lottie/Quran.json', repeat: true),
            ),
            SizedBox(height: spacing),
            Text(
              'search_searching'.tr(),
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsList(
    List results,
    bool isLoadingMore,
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    // Fixed smaller values in landscape
    final horizontalPadding = isLandscape ? 12.0 : responsive.sp(24);
    final verticalPadding = isLandscape ? 4.0 : responsive.sp(8);
    final loaderPadding = isLandscape ? 8.0 : responsive.sp(16);
    final loaderSize = isLandscape ? 40.0 : responsive.sp(60);

    // Use list in landscape, not grid - prevents RenderFlex overflow
    if (isLandscape) {
      return ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        itemCount: results.length + (isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == results.length) {
            return Padding(
              padding: EdgeInsets.all(loaderPadding),
              child: Center(
                child: SizedBox(
                  width: loaderSize,
                  height: loaderSize,
                  child: Lottie.asset('assets/lottie/Quran.json', repeat: true),
                ),
              ),
            );
          }

          final ayah = results[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SearchResultCard(
              ayah: ayah,
              isDark: isDark,
              searchQuery: _searchController.text.trim(),
              isCompact: true,
              onTap: () => _navigateToAyah(ayah, isArabic),
            ),
          );
        },
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      itemCount: results.length + (isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == results.length) {
          return Padding(
            padding: EdgeInsets.all(loaderPadding),
            child: Center(
              child: SizedBox(
                width: loaderSize,
                height: loaderSize,
                child: Lottie.asset('assets/lottie/Quran.json', repeat: true),
              ),
            ),
          );
        }

        final ayah = results[index];
        return SearchResultCard(
          ayah: ayah,
          isDark: isDark,
          searchQuery: _searchController.text.trim(),
          onTap: () => _navigateToAyah(ayah, isArabic),
        );
      },
    );
  }

  void _navigateToAyah(dynamic ayah, bool isArabic) {
    logger.log('🔍 Opening ModeSelectionScreen for:');
    logger.log(
      '  Surah: ${ayah.surah.number} - ${isArabic ? ayah.surah.name : ayah.surah.englishName}',
    );
    logger.log('  AyahIndex: ${ayah.numberInSurah}');

    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (_) => ModeSelectionScreen(
            surahNumber: ayah.surah.number,
            surahName: isArabic ? ayah.surah.name : ayah.surah.englishName,
            initialAyahIndex: ayah.numberInSurah,
          ),
        ),
      );
    }
  }

  Widget _buildEmptyState(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    // Use much smaller sizes in landscape to prevent overflow
    final iconContainerSize = isLandscape ? 80.0 : responsive.sp(160);
    final lottieSize = isLandscape ? 60.0 : responsive.sp(120);
    final titleSize = isLandscape ? 16.0 : responsive.fontSize(22);
    final subtitleSize = isLandscape ? 12.0 : responsive.fontSize(14);
    final spacing = isLandscape ? 12.0 : responsive.sp(32);

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.sp(24),
          vertical: isLandscape ? 8 : responsive.sp(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated Quran Lottie
            Container(
              width: iconContainerSize,
              height: iconContainerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF10B981).withValues(alpha: 0.15),
                    const Color(0xFF10B981).withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Center(
                child: SizedBox(
                  width: lottieSize,
                  height: lottieSize,
                  child: Lottie.asset('assets/lottie/Quran.json', repeat: true),
                ),
              ),
            ),
            SizedBox(height: spacing),
            Text(
              'search_empty_title'.tr(),
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: isLandscape ? 6 : responsive.sp(12)),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isLandscape ? 16 : responsive.sp(48),
              ),
              child: Text(
                'search_empty_subtitle'.tr(),
                textAlign: TextAlign.center,
                maxLines: isLandscape ? 2 : 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: subtitleSize,
                  height: 1.4,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.6)
                      : Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildTipChip(String text, bool isDark, Responsive responsive) {
  //   return GestureDetector(
  //     onTap: () {
  //       _searchController.text = text;
  //       _onSearchChanged(text);
  //     },
  //     child: Container(
  //       padding: EdgeInsets.symmetric(
  //         horizontal: responsive.sp(16),
  //         vertical: responsive.sp(10),
  //       ),
  //       decoration: BoxDecoration(
  //         color: isDark
  //             ? Colors.white.withValues(alpha: 0.08)
  //             : const Color(0xFF10B981).withValues(alpha: 0.1),
  //         borderRadius: BorderRadius.circular(responsive.radius(20)),
  //         border: Border.all(
  //           color: isDark
  //               ? Colors.white.withValues(alpha: 0.15)
  //               : const Color(0xFF10B981).withValues(alpha: 0.3),
  //         ),
  //       ),
  //       child: Text(
  //         text,
  //         style: TextStyle(
  //           fontFamily: 'Amiri',
  //           fontSize: responsive.fontSize(14),
  //           color: isDark ? Colors.white70 : const Color(0xFF059669),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildNoResultsState(
    bool isDark,
    bool isArabic,
    String keyword,
    Responsive responsive,
    bool isLandscape,
  ) {
    final iconSize = isLandscape ? 40.0 : responsive.iconSize(72);
    final iconPadding = isLandscape ? 16.0 : responsive.sp(32);
    final titleSize = isLandscape ? 16.0 : responsive.fontSize(22);
    final subtitleSize = isLandscape ? 12.0 : responsive.fontSize(14);

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.sp(24),
          vertical: isLandscape ? 8 : responsive.sp(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(iconPadding),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.orange.withValues(alpha: 0.15),
                    Colors.orange.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: iconSize,
                color: Colors.orange,
              ),
            ),
            SizedBox(height: isLandscape ? 12 : responsive.sp(24)),
            Text(
              'search_no_results_title'.tr(),
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: isLandscape ? 6 : responsive.sp(12)),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isLandscape ? 16 : responsive.sp(48),
              ),
              child: Text(
                'search_no_results_subtitle'.tr(
                  namedArgs: {'keyword': keyword},
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: subtitleSize,
                  height: 1.4,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.6)
                      : Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(
    bool isDark,
    bool isArabic,
    String message,
    bool isNetworkError,
    Responsive responsive,
    bool isLandscape,
  ) {
    final iconSize = isLandscape ? 40.0 : responsive.iconSize(72);
    final iconPadding = isLandscape ? 16.0 : responsive.sp(32);
    final titleSize = isLandscape ? 14.0 : responsive.fontSize(18);
    final buttonPaddingH = isLandscape ? 20.0 : responsive.sp(32);
    final buttonPaddingV = isLandscape ? 10.0 : responsive.sp(14);

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.sp(24),
          vertical: isLandscape ? 8 : responsive.sp(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(iconPadding),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.red.withValues(alpha: 0.15),
                    Colors.red.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Icon(
                isNetworkError
                    ? Icons.wifi_off_rounded
                    : Icons.error_outline_rounded,
                size: iconSize,
                color: Colors.red,
              ),
            ),
            SizedBox(height: isLandscape ? 12 : responsive.sp(24)),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isLandscape ? 16 : responsive.sp(32),
              ),
              child: Text(
                message.tr(),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: titleSize,
                  fontWeight: FontWeight.bold,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ),
            SizedBox(height: isLandscape ? 12 : responsive.sp(24)),
            GestureDetector(
              onTap: () {
                final query = _searchController.text.trim();
                if (query.isNotEmpty) {
                  context.read<SearchCubit>().search(query);
                }
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: buttonPaddingH,
                  vertical: buttonPaddingV,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF059669)],
                  ),
                  borderRadius: BorderRadius.circular(responsive.radius(25)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF10B981).withValues(alpha: 0.4),
                      blurRadius: responsive.sp(16),
                      offset: Offset(0, responsive.sp(4)),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: isLandscape ? 16 : responsive.iconSize(20),
                    ),
                    SizedBox(width: isLandscape ? 6 : responsive.sp(8)),
                    Text(
                      'common_retry'.tr(),
                      style: TextStyle(
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: isLandscape ? 12.0 : responsive.fontSize(14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
