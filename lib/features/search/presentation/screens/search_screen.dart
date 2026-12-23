import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:async';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/search/presentation/cubit/search_cubit.dart';
import 'package:furqan/features/search/presentation/widgets/search_result_card.dart';
import 'package:furqan/features/reading/presentation/screens/mode_selection.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/services/global_audio_manager.dart';

part 'search_feedback.dart';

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
  List<String> _searchHistory = const [];
  bool _isHistoryLoading = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _searchFocusNode.addListener(_onSearchFocusChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _searchFocusNode.removeListener(_onSearchFocusChanged);
    _searchFocusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchFocusChanged() {
    if (_searchFocusNode.hasFocus && _searchController.text.trim().isEmpty) {
      _loadSearchHistory();
    }
  }

  Future<void> _loadSearchHistory() async {
    if (!mounted) return;
    setState(() => _isHistoryLoading = true);
    try {
      final history = await context.read<SearchCubit>().getSearchHistory();
      if (!mounted) return;
      setState(() {
        _searchHistory = history;
      });
    } finally {
      if (mounted) {
        setState(() => _isHistoryLoading = false);
      }
    }
  }

  Future<void> _clearSearchHistory() async {
    await context.read<SearchCubit>().clearSearchHistory();
    if (!mounted) return;
    setState(() {
      _searchHistory = const [];
    });
  }

  void _onScroll() {
    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      final state = context.read<SearchCubit>().state;
      if (state is SearchSuccess && state.hasMore) {
        context.read<SearchCubit>().loadMore();
      }
    }
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    final cubit = context.read<SearchCubit>();
    final keyword = query.trim();
    setState(() {});
    if (RegExp(r'[a-zA-Z]').hasMatch(keyword)) {
      cubit.showNotSupported();
      return;
    }

    // Stop the previous request immediately, including during the debounce.
    cubit.clearSearch();
    if (keyword.isEmpty && _searchFocusNode.hasFocus) {
      _loadSearchHistory();
    }
    if (keyword.length < 2) return;
    _debounce = Timer(const Duration(milliseconds: 500), () {
      cubit.search(keyword, exactSearch: _exactSearch);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    FurqanColors.night,
                    FurqanColors.nightRaised,
                    FurqanColors.night,
                  ]
                : [
                    const Color(0xFFF8FAFC),
                    FurqanColors.hairline,
                    const Color(0xFFF1F5F9),
                  ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            const AnimatedBackground(),
            SafeArea(
              bottom: false,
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

  Widget _buildPortraitLayout(
    bool isDark,
    bool isArabic,
    Responsive responsive,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(isDark, isArabic, responsive, false),
        SizedBox(height: responsive.sp(8)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: responsive.sp(24)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: _buildSearchBar(isDark, isArabic, responsive)),
              const SizedBox(width: FurqanSpace.md),
              _buildExactSearchToggle(isDark, isArabic, false),
            ],
          ),
        ),
        SizedBox(height: responsive.sp(16)),
        Expanded(
          child: _buildResultsContent(isDark, isArabic, responsive, false),
        ),
        SizedBox(height: responsive.sp(20)),
      ],
    );
  }

  Widget _buildLandscapeLayout(
    bool isDark,
    bool isArabic,
    Responsive responsive,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              AppBackButton(
                onPressed: () => Navigator.of(context).pop(),
                color: isDark ? Colors.white : FurqanColors.night,
                size: 20,
              ),
              const SizedBox(width: FurqanSpace.sm),
              Text(
                'search_title'.tr(),
                style: TextStyle(
                  fontSize: FurqanType.stat,
                  fontWeight: FontWeight.bold,
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                  color: isDark ? Colors.white : FurqanColors.night,
                ),
              ),
              const SizedBox(width: FurqanSpace.xl),
              Expanded(child: _buildSearchBar(isDark, isArabic, responsive)),
              const SizedBox(width: FurqanSpace.md),
              _buildExactSearchToggle(isDark, isArabic, true),
            ],
          ),
        ),
        Expanded(
          child: _buildResultsContent(isDark, isArabic, responsive, true),
        ),
      ],
    );
  }

  Widget _buildHeader(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        responsive.sp(24),
        responsive.sp(16),
        responsive.sp(24),
        responsive.sp(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppBackButton(
                onPressed: () => Navigator.of(context).pop(),
                color: isDark ? Colors.white : FurqanColors.night,
                size: 20,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'search_title'.tr(),
                      style: TextStyle(
                        fontSize: responsive.fontSize(22),
                        fontWeight: FontWeight.bold,
                        fontFamily: isArabic ? FurqanType.arabicFamily : null,
                        color: isDark ? Colors.white : FurqanColors.night,
                      ),
                    ),
                    Text(
                      'search_subtitle'.tr(),
                      style: TextStyle(
                        fontSize: responsive.fontSize(12),
                        fontFamily: isArabic ? FurqanType.arabicFamily : null,
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.6)
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark, bool isArabic, Responsive responsive) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: isDark ? FurqanColors.nightRaised : Colors.white,
        borderRadius: BorderRadius.circular(FurqanRadius.sm),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : FurqanColors.emeraldBright.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: FurqanColors.emeraldBright.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: FurqanSpace.lg),
          const Icon(Icons.search_rounded, color: FurqanColors.emeraldBright),
          const SizedBox(width: FurqanSpace.md),
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _searchFocusNode.unfocus(),
              textDirection: isArabic
                  ? ui.TextDirection.rtl
                  : ui.TextDirection.ltr,
              style: TextStyle(
                fontSize: 14,
                fontFamily: isArabic ? FurqanType.arabicFamily : null,
                color: isDark ? Colors.white : FurqanColors.night,
              ),
              decoration: InputDecoration(
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                filled: false,
                hintText: 'search_hint'.tr(),
                hintStyle: TextStyle(
                  fontSize: 14,
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.4)
                      : Colors.grey.shade400,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              onPressed: () {
                _debounce?.cancel();
                _searchController.clear();
                context.read<SearchCubit>().clearSearch();
                if (_searchFocusNode.hasFocus) {
                  _loadSearchHistory();
                }
                setState(() {});
              },
              icon: Icon(
                Icons.close_rounded,
                size: 20,
                color: isDark ? Colors.white60 : Colors.grey.shade600,
              ),
            )
          else
            const SizedBox(width: FurqanSpace.md),
        ],
      ),
    );
  }

  Widget _buildExactSearchToggle(bool isDark, bool isArabic, bool isLandscape) {
    return Tooltip(
      message: 'search_exact_match'.tr(),
      child: GestureDetector(
        onTap: () {
          setState(() => _exactSearch = !_exactSearch);
          final query = _searchController.text.trim();
          if (query.length >= 2 && !RegExp(r'[a-zA-Z]').hasMatch(query)) {
            _debounce?.cancel();
            context.read<SearchCubit>().search(
              query,
              exactSearch: _exactSearch,
            );
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: _exactSearch
                ? FurqanColors.emeraldBright
                : (isDark ? FurqanColors.nightRaised : Colors.white),
            borderRadius: BorderRadius.circular(FurqanRadius.sm),
            border: Border.all(
              color: _exactSearch
                  ? FurqanColors.emerald
                  : (isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : FurqanColors.emeraldBright.withValues(alpha: 0.2)),
            ),
            boxShadow: [
              BoxShadow(
                color: _exactSearch
                    ? FurqanColors.emeraldBright.withValues(alpha: 0.3)
                    : FurqanColors.emeraldBright.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _exactSearch
                    ? Icons.filter_alt_off_rounded
                    : Icons.filter_alt_rounded,
                size: 20,
                color: _exactSearch ? Colors.white : FurqanColors.emeraldBright,
              ),
              const SizedBox(height: FurqanSpace.xxs),
              Text(
                'search_exact_label'.tr(),
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                  color: _exactSearch ? Colors.white : FurqanColors.emeraldBright,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsContent(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    return BlocBuilder<SearchCubit, SearchState>(
      // Only rebuild when state type or results change
      buildWhen: (previous, current) {
        // Always rebuild on type change
        if (previous.runtimeType != current.runtimeType) return true;
        // For SearchSuccess, rebuild if results change
        if (previous is SearchSuccess && current is SearchSuccess) {
          return previous.results.length != current.results.length ||
              previous.isLoadingMore != current.isLoadingMore ||
              previous.hasMore != current.hasMore ||
              previous.offset != current.offset;
        }
        return true;
      },
      builder: (context, state) {
        if (_searchFocusNode.hasFocus &&
            _searchController.text.trim().isEmpty) {
          return _buildSearchHistory(isDark, isArabic, responsive, isLandscape);
        }

        if (state is SearchInitial) {
          return _buildEmptyState(isDark, isArabic, responsive, isLandscape);
        } else if (state is SearchLoading) {
          return _buildLoadingState(isDark, responsive, isLandscape);
        } else if (state is SearchSuccess) {
          return _buildResultsList(
            state.results,
            state.isLoadingMore,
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
        } else if (state is SearchNotSupported) {
          return _buildNotSupportedState(
            isDark,
            isArabic,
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

  Widget _buildLoadingState(
    bool isDark,
    Responsive responsive,
    bool isLandscape,
  ) {
    return SingleChildScrollView(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                color: FurqanColors.emeraldBright,
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: FurqanSpace.lg),
            Text(
              'search_searching'.tr(),
              style: TextStyle(
                fontSize: 16,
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
    List<dynamic> results,
    bool isLoadingMore,
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(horizontal: responsive.sp(24), vertical: 8),
      itemCount: results.length + (isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == results.length) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(
              child: CircularProgressIndicator(
                color: FurqanColors.emeraldBright,
                strokeWidth: 2,
              ),
            ),
          );
        }

        final ayah = results[index];
        return SearchResultCard(
          key: ValueKey(ayah.number),
          ayah: ayah,
          isDark: isDark,
          searchQuery: _searchController.text.trim(),
          onTap: () => _navigateToAyah(ayah, isArabic),
        );
      },
    );
  }

  Future<void> _navigateToAyah(dynamic ayah, bool isArabic) async {
    final cubit = context.read<SearchCubit>();
    final navigator = Navigator.of(context, rootNavigator: true);
    final keyword = _searchController.text.trim();
    if (keyword.isNotEmpty) {
      await cubit.saveSearchQuery(keyword);
      if (_searchFocusNode.hasFocus) {
        await _loadSearchHistory();
      }
    }

    // Stop any playing audio before navigating
    GlobalAudioManager().stopAll();

    if (!mounted) return;
    navigator.push(
      MaterialPageRoute(
        builder: (_) => ModeSelectionScreen(
          surahNumber: ayah.surah.number,
          surahName: isArabic ? ayah.surah.name : ayah.surah.englishName,
          // initialAyahNumber is now 1-indexed (matches ayah numberInSurah)
          // ReadingSessionScreen handles conversion to 0-indexed array position
          initialAyahNumber: ayah.numberInSurah,
        ),
      ),
    );
  }

  Widget _buildSearchHistory(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    if (_isHistoryLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: FurqanColors.emeraldBright,
          strokeWidth: 2,
        ),
      );
    }

    if (_searchHistory.isEmpty) {
      return _buildEmptyState(isDark, isArabic, responsive, isLandscape);
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        responsive.sp(24),
        0,
        responsive.sp(24),
        responsive.sp(12),
      ),
      itemCount: _searchHistory.length + 1,
      separatorBuilder: (_, index) =>
          index == 0 ? const SizedBox(height: FurqanSpace.sm) : const SizedBox(height: FurqanSpace.sm),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'عمليات البحث الأخيرة' : 'Recent searches',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                  color: isDark ? Colors.white70 : const Color(0xFF334155),
                ),
              ),
              TextButton(
                onPressed: _clearSearchHistory,
                child: Text(
                  isArabic ? 'مسح' : 'Clear',
                  style: TextStyle(
                    color: FurqanColors.emeraldBright,
                    fontFamily: isArabic ? FurqanType.arabicFamily : null,
                  ),
                ),
              ),
            ],
          );
        }

        final query = _searchHistory[index - 1];
        return InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            _debounce?.cancel();
            _searchController.text = query;
            _searchController.selection = TextSelection.fromPosition(
              TextPosition(offset: query.length),
            );
            context.read<SearchCubit>().search(
              query,
              exactSearch: _exactSearch,
            );
            setState(() {});
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : FurqanColors.emeraldBright.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.history_rounded,
                  size: 18,
                  color: FurqanColors.emeraldBright,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    query,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: isArabic ? FurqanType.arabicFamily : null,
                      color: isDark ? Colors.white : FurqanColors.night,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

}
