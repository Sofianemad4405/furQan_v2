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
              const SizedBox(width: 12),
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
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'search_title'.tr(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(child: _buildSearchBar(isDark, isArabic, responsive)),
              const SizedBox(width: 12),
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
                color: isDark ? Colors.white : const Color(0xFF0F172A),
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
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'search_subtitle'.tr(),
                      style: TextStyle(
                        fontSize: responsive.fontSize(12),
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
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
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : const Color(0xFF10B981).withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.search_rounded, color: Color(0xFF10B981)),
          const SizedBox(width: 12),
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
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                filled: false,
                hintText: 'search_hint'.tr(),
                hintStyle: TextStyle(
                  fontSize: 14,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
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
            const SizedBox(width: 12),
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
                ? const Color(0xFF10B981)
                : (isDark ? const Color(0xFF1E293B) : Colors.white),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _exactSearch
                  ? const Color(0xFF059669)
                  : (isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : const Color(0xFF10B981).withValues(alpha: 0.2)),
            ),
            boxShadow: [
              BoxShadow(
                color: _exactSearch
                    ? const Color(0xFF10B981).withValues(alpha: 0.3)
                    : const Color(0xFF10B981).withValues(alpha: 0.05),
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
                color: _exactSearch ? Colors.white : const Color(0xFF10B981),
              ),
              const SizedBox(height: 2),
              Text(
                'search_exact_label'.tr(),
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: _exactSearch ? Colors.white : const Color(0xFF10B981),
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
                color: Color(0xFF10B981),
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: 16),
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
                color: Color(0xFF10B981),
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
          color: Color(0xFF10B981),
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
          index == 0 ? const SizedBox(height: 8) : const SizedBox(height: 8),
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
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: isDark ? Colors.white70 : const Color(0xFF334155),
                ),
              ),
              TextButton(
                onPressed: _clearSearchHistory,
                child: Text(
                  isArabic ? 'مسح' : 'Clear',
                  style: TextStyle(
                    color: const Color(0xFF10B981),
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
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
                    : const Color(0xFF10B981).withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.history_rounded,
                  size: 18,
                  color: Color(0xFF10B981),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    query,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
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

  Widget _buildEmptyState(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: responsive.sp(48)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (const Color(0xFF10B981)).withValues(alpha: 0.1),
              ),
              child: const Icon(
                Icons.search_rounded,
                size: 60,
                color: Color(0xFF10B981),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'search_empty_title'.tr(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'search_empty_subtitle'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.white60 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState(
    bool isDark,
    bool isArabic,
    String keyword,
    Responsive responsive,
    bool isLandscape,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded, size: 72, color: Colors.orange),
          const SizedBox(height: 24),
          Text(
            'search_no_results_title'.tr(),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'search_no_results_subtitle'.tr(namedArgs: {'keyword': keyword}),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              color: isDark ? Colors.white60 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotSupportedState(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    bool isLandscape,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.translate_rounded,
            size: 72,
            color: isDark ? Colors.orange.shade300 : Colors.orange,
          ),
          const SizedBox(height: 24),
          Text(
            'search_arabic_only_title'.tr(),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'search_arabic_only_subtitle'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.white60 : Colors.grey.shade600,
              ),
            ),
          ),
        ],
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isNetworkError
                ? Icons.wifi_off_rounded
                : Icons.error_outline_rounded,
            size: 72,
            color: Colors.red,
          ),
          const SizedBox(height: 24),
          Text(
            message.tr(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              final query = _searchController.text.trim();
              if (query.isNotEmpty) {
                context.read<SearchCubit>().search(
                  query,
                  exactSearch: _exactSearch,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: Text('common_retry'.tr()),
          ),
        ],
      ),
    );
  }
}
