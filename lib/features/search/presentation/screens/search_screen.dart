import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
        child: SafeArea(
          child: GestureDetector(
            onTap: () => _searchFocusNode.unfocus(),
            child: Column(
              children: [
                // Header with glassmorphism effect
                _buildHeader(isDark, isArabic, responsive),

                // Search Bar with modern design
                _buildSearchBar(isDark, isArabic, responsive),

                SizedBox(height: responsive.sp(12)),

                // Exact Search Toggle with animation
                _buildExactSearchToggle(isDark, isArabic, responsive),

                SizedBox(height: responsive.sp(8)),

                // Results
                Expanded(
                  child: BlocBuilder<SearchCubit, SearchState>(
                    builder: (context, state) {
                      if (state is SearchInitial) {
                        return _buildEmptyState(isDark, isArabic, responsive);
                      } else if (state is SearchLoading) {
                        return _buildLoadingState(isDark, responsive);
                      } else if (state is SearchSuccess ||
                          state is SearchLoadingMore) {
                        final results = state is SearchSuccess
                            ? state.results
                            : (state as SearchLoadingMore).currentResults;

                        return _buildResultsList(
                          results,
                          state is SearchLoadingMore,
                          isDark,
                          isArabic,
                          responsive,
                        );
                      } else if (state is SearchEmpty) {
                        return _buildNoResultsState(
                          isDark,
                          isArabic,
                          state.keyword,
                          responsive,
                        );
                      } else if (state is SearchError) {
                        return _buildErrorState(
                          isDark,
                          isArabic,
                          state.message,
                          state.isNetworkError,
                          responsive,
                        );
                      }

                      return const SizedBox.shrink();
                    },
                  ),
                ),

                // Bottom padding for nav bar
                SizedBox(height: responsive.sp(70)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark, bool isArabic, Responsive responsive) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        responsive.sp(24),
        responsive.sp(16),
        responsive.sp(24),
        responsive.sp(8),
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
                    fontSize: responsive.fontSize(24),
                    fontWeight: FontWeight.bold,
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: responsive.sp(4)),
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
    );
  }

  Widget _buildSearchBar(bool isDark, bool isArabic, Responsive responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: responsive.sp(24)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF1E293B), const Color(0xFF334155)]
                : [Colors.white, Colors.grey.shade50],
          ),
          borderRadius: BorderRadius.circular(responsive.radius(20)),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : const Color(0xFF10B981).withValues(alpha: 0.3),
            width: 1.5,
          ),
          // boxShadow: [
          //   BoxShadow(
          //     color: isDark
          //         ? Colors.black.withValues(alpha: 0.3)
          //         : const Color(0xFF10B981).withValues(alpha: 0.15),
          //     blurRadius: responsive.sp(20),
          //     offset: Offset(0, responsive.sp(8)),
          //   ),
          // ],
        ),
        child: Row(
          children: [
            SizedBox(width: responsive.sp(16)),
            // Search icon with animation
            Icon(
              Icons.search_rounded,
              color: const Color(0xFF10B981),
              size: responsive.iconSize(22),
            ),
            SizedBox(width: responsive.sp(12)),
            Expanded(
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _searchFocusNode.unfocus(),
                style: TextStyle(
                  fontSize: responsive.fontSize(15),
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
                    vertical: responsive.sp(16),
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
                  padding: EdgeInsets.all(responsive.sp(8)),
                  margin: EdgeInsets.only(right: responsive.sp(8)),
                  // decoration: BoxDecoration(
                  //   color: isDark
                  //       ? Colors.white.withValues(alpha: 0.1)
                  //       : Colors.grey.shade200,
                  //   shape: BoxShape.circle,
                  // ),
                  child: Icon(
                    Icons.close_rounded,
                    color: isDark ? Colors.white60 : Colors.grey.shade600,
                    size: responsive.iconSize(18),
                  ),
                ),
              )
            else
              SizedBox(width: responsive.sp(16)),
          ],
        ),
      ),
    );
  }

  Widget _buildExactSearchToggle(
    bool isDark,
    bool isArabic,
    Responsive responsive,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: responsive.sp(24)),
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
                horizontal: responsive.sp(16),
                vertical: responsive.sp(10),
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
                borderRadius: BorderRadius.circular(responsive.radius(25)),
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
                          blurRadius: responsive.sp(12),
                          offset: Offset(0, responsive.sp(4)),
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
                      size: responsive.iconSize(18),
                      color: _exactSearch
                          ? Colors.white
                          : (isDark ? Colors.white60 : const Color(0xFF10B981)),
                    ),
                  ),
                  SizedBox(width: responsive.sp(8)),
                  Text(
                    'search_exact_match'.tr(),
                    style: TextStyle(
                      fontSize: responsive.fontSize(13),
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

  Widget _buildLoadingState(bool isDark, Responsive responsive) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: responsive.sp(100),
            height: responsive.sp(100),
            child: Lottie.asset('assets/lottie/Quran.json', repeat: true),
          ),
          SizedBox(height: responsive.sp(24)),
          Text(
            'search_searching'.tr(),
            style: TextStyle(
              fontSize: responsive.fontSize(16),
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsList(
    List results,
    bool isLoadingMore,
    bool isDark,
    bool isArabic,
    Responsive responsive,
  ) {
    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(24),
        vertical: responsive.sp(8),
      ),
      itemCount: results.length + (isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == results.length) {
          return Padding(
            padding: EdgeInsets.all(responsive.sp(16)),
            child: Center(
              child: SizedBox(
                width: responsive.sp(60),
                height: responsive.sp(60),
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
          onTap: () {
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
                    surahName: isArabic
                        ? ayah.surah.name
                        : ayah.surah.englishName,
                    initialAyahIndex: ayah.numberInSurah,
                  ),
                ),
              );
            }
          },
        );
      },
    );
  }

  Widget _buildEmptyState(bool isDark, bool isArabic, Responsive responsive) {
    return SingleChildScrollView(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.55,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated Quran Lottie
            Container(
              width: responsive.sp(160),
              height: responsive.sp(160),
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
                  width: responsive.sp(120),
                  height: responsive.sp(120),
                  child: Lottie.asset('assets/lottie/Quran.json', repeat: true),
                ),
              ),
            ),
            SizedBox(height: responsive.sp(32)),
            Text(
              'search_empty_title'.tr(),
              style: TextStyle(
                fontSize: responsive.fontSize(22),
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            SizedBox(height: responsive.sp(12)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: responsive.sp(48)),
              child: Text(
                'search_empty_subtitle'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: responsive.fontSize(14),
                  height: 1.5,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.6)
                      : Colors.grey.shade600,
                ),
              ),
            ),
            // SizedBox(height: responsive.sp(32)),
            // // Search tip chips
            // Wrap(
            //   spacing: responsive.sp(8),
            //   runSpacing: responsive.sp(8),
            //   alignment: WrapAlignment.center,
            //   children: [
            //     _buildTipChip('الفاتحة', isDark, responsive),
            //     _buildTipChip('الرحمن', isDark, responsive),
            //     _buildTipChip('الكهف', isDark, responsive),
            //   ],
            // ),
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
  ) {
    return SingleChildScrollView(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.55,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(responsive.sp(32)),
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
                size: responsive.iconSize(72),
                color: Colors.orange,
              ),
            ),
            SizedBox(height: responsive.sp(24)),
            Text(
              'search_no_results_title'.tr(),
              style: TextStyle(
                fontSize: responsive.fontSize(22),
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            SizedBox(height: responsive.sp(12)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: responsive.sp(48)),
              child: Text(
                'search_no_results_subtitle'.tr(
                  namedArgs: {'keyword': keyword},
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: responsive.fontSize(14),
                  height: 1.5,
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
  ) {
    return SingleChildScrollView(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.55,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(responsive.sp(32)),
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
                size: responsive.iconSize(72),
                color: Colors.red,
              ),
            ),
            SizedBox(height: responsive.sp(24)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: responsive.sp(32)),
              child: Text(
                message.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: responsive.fontSize(18),
                  fontWeight: FontWeight.bold,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ),
            SizedBox(height: responsive.sp(24)),
            GestureDetector(
              onTap: () {
                final query = _searchController.text.trim();
                if (query.isNotEmpty) {
                  context.read<SearchCubit>().search(query);
                }
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.sp(32),
                  vertical: responsive.sp(14),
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
                      size: responsive.iconSize(20),
                    ),
                    SizedBox(width: responsive.sp(8)),
                    Text(
                      'common_retry'.tr(),
                      style: TextStyle(
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: responsive.fontSize(14),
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
