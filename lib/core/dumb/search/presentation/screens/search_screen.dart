import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/dumb/search/presentation/cubit/search_cubit.dart';
import 'package:furqan/core/dumb/search/presentation/widgets/search_result_card.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/dumb/reading/presentation/screens/mode_selection.dart';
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
  bool _exactSearch = false; // Exact search toggle state

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // Listen to keyboard state to unfocus when keyboard closes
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
    // Unfocus text field when scrolling to hide keyboard
    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }

    // Trigger load more when scrolled to 80% of content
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
    // Cancel previous timer
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // Start new timer for debouncing (500ms delay)
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (query.trim().isEmpty) {
        context.read<SearchCubit>().clearSearch();
      } else if (query.trim().length >= 2) {
        // Only search if query has at least 2 characters
        // Use the _exactSearch state
        context.read<SearchCubit>().search(
          query.trim(),
          exactSearch: _exactSearch,
        );
      }
    });

    setState(() {}); // Update UI to show/hide clear button
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0F172A)
          : const Color(0xFFF8FAFC),
      // Set resizeToAvoidBottomInset to false to prevent bottom nav from floating
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: GestureDetector(
          // Tap anywhere to dismiss keyboard
          onTap: () => _searchFocusNode.unfocus(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 70),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Page Title
                Text(
                  'search_title'.tr(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  'search_subtitle'.tr(),
                  style: TextStyle(
                    fontSize: 8,
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 16),

                // Search TextField
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.black.withValues(alpha: 0.1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: _onSearchChanged,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _searchFocusNode.unfocus(),
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    decoration: InputDecoration(
                      hintText: 'search_hint'.tr(),
                      hintStyle: TextStyle(
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        color: isDark ? Colors.white38 : Colors.black38,
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 800),
                          tween: Tween(begin: 0.0, end: 1.0),
                          curve: Curves.easeOut,
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: 0.8 + (0.2 * value),
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF10B981),
                                      Color(0xFF0EA5E9),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.search,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: isDark ? Colors.white60 : Colors.black54,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                context.read<SearchCubit>().clearSearch();
                                setState(() {});
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Exact Search Toggle
                GestureDetector(
                  onTap: () {
                    setState(() => _exactSearch = !_exactSearch);
                    // Re-run search if there's a query
                    final query = _searchController.text.trim();
                    if (query.isNotEmpty && query.length >= 2) {
                      context.read<SearchCubit>().search(
                        query,
                        exactSearch: _exactSearch,
                      );
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _exactSearch
                              ? const Color(0xFF10B981)
                              : (isDark
                                    ? Colors.white.withValues(alpha: 0.1)
                                    : Colors.black.withValues(alpha: 0.05)),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _exactSearch
                                ? const Color(0xFF10B981)
                                : (isDark
                                      ? Colors.white.withValues(alpha: 0.2)
                                      : Colors.black.withValues(alpha: 0.1)),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              transitionBuilder: (child, animation) {
                                return ScaleTransition(
                                  scale: animation,
                                  child: child,
                                );
                              },
                              child: Icon(
                                _exactSearch
                                    ? Icons.check_circle
                                    : Icons.check_circle_outline,
                                key: ValueKey(_exactSearch),
                                size: 16,
                                color: _exactSearch
                                    ? Colors.white
                                    : (isDark
                                          ? Colors.white60
                                          : Colors.black54),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'search_exact_match'.tr(),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                fontFamily: isArabic
                                    ? 'IBM Plex Sans Arabic'
                                    : null,
                                color: _exactSearch
                                    ? Colors.white
                                    : (isDark
                                          ? Colors.white70
                                          : Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Results
                Expanded(
                  child: BlocBuilder<SearchCubit, SearchState>(
                    builder: (context, state) {
                      if (state is SearchInitial) {
                        return Center(
                          child: _buildEmptyState(isDark, isArabic),
                        );
                      } else if (state is SearchLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF10B981),
                            ),
                          ),
                        );
                      } else if (state is SearchSuccess ||
                          state is SearchLoadingMore) {
                        final results = state is SearchSuccess
                            ? state.results
                            : (state as SearchLoadingMore).currentResults;

                        return ListView.builder(
                          controller: _scrollController,
                          itemCount:
                              results.length +
                              (state is SearchLoadingMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == results.length) {
                              // Loading more indicator
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Color(0xFF10B981),
                                    ),
                                  ),
                                ),
                              );
                            }

                            final ayah = results[index];
                            final isArabic =
                                context.locale.languageCode == 'ar';
                            return SearchResultCard(
                              ayah: ayah,
                              isDark: isDark,
                              onTap: () {
                                logger.log(
                                  '🔍 Opening ModeSelectionScreen for:',
                                );
                                logger.log(
                                  '  Surah: ${ayah.surah.number} - ${isArabic ? ayah.surah.name : ayah.surah.englishName}',
                                );
                                logger.log(
                                  '  AyahIndex: ${ayah.numberInSurah}',
                                );

                                // Navigate with root navigator to ensure it covers the bottom nav bar
                                // but use the same simple pattern as the working surah_selection_dialog.
                                // We don't need to provide a new ReadingCubit because it's already provided in main.dart.
                                if (context.mounted) {
                                  Navigator.of(
                                    context,
                                    rootNavigator: true,
                                  ).push(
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
                      } else if (state is SearchEmpty) {
                        return Center(
                          child: _buildNoResultsState(
                            isDark,
                            isArabic,
                            state.keyword,
                          ),
                        );
                      } else if (state is SearchError) {
                        return Center(
                          child: _buildErrorState(
                            isDark,
                            isArabic,
                            state.message,
                            state.isNetworkError,
                          ),
                        );
                      }

                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark, bool isArabic) {
    return SingleChildScrollView(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
              ),
              child: const Icon(
                Icons.search,
                size: 64,
                color: Color(0xFF10B981),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'search_empty_title'.tr(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'search_empty_subtitle'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState(bool isDark, bool isArabic, String keyword) {
    return SingleChildScrollView(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange.withValues(alpha: 0.1),
              ),
              child: const Icon(
                Icons.search_off,
                size: 64,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'search_no_results_title'.tr(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'search_no_results_subtitle'.tr(
                  namedArgs: {'keyword': keyword},
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: isDark ? Colors.white60 : Colors.black54,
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
  ) {
    return SingleChildScrollView(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red.withValues(alpha: 0.1),
              ),
              child: Icon(
                isNetworkError ? Icons.wifi_off : Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              message.tr(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final query = _searchController.text.trim();
                if (query.isNotEmpty) {
                  context.read<SearchCubit>().search(query);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'common_retry'.tr(),
                style: TextStyle(
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
