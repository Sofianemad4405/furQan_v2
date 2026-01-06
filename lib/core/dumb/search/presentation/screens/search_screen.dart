import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/dumb/search/presentation/cubit/search_cubit.dart';
import 'package:furqan/core/dumb/search/presentation/widgets/search_result_card.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/dumb/reading/presentation/screens/mode_selection.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = context.read<SearchCubit>().state;
      if (state is SearchSuccess && state.hasMore) {
        context.read<SearchCubit>().loadMore();
      }
    }
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      context.read<SearchCubit>().search(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final isDark = context.watch<ThemeCubit>().isDarkMood();

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0F172A)
          : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Page Title
              Text(
                'search_title'.tr(),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              Text(
                'search_subtitle'.tr(),
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
              const SizedBox(height: 24),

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
                  onSubmitted: (_) => _performSearch(),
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
                    prefixIcon: Icon(
                      Icons.search,
                      color: isDark ? Colors.white60 : Colors.black54,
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
                  onChanged: (value) => setState(() {}),
                ),
              ),
              const SizedBox(height: 24),

              // Results
              Expanded(
                child: BlocBuilder<SearchCubit, SearchState>(
                  builder: (context, state) {
                    if (state is SearchInitial) {
                      return _buildEmptyState(isDark, isArabic);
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
                          final isArabic = context.locale.languageCode == 'ar';
                          return SearchResultCard(
                            ayah: ayah,
                            isDark: isDark,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ModeSelectionScreen(
                                    surahNumber: ayah.surah.number,
                                    surahName: isArabic
                                        ? ayah.surah.name
                                        : ayah.surah.englishName,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    } else if (state is SearchEmpty) {
                      return _buildNoResultsState(
                        isDark,
                        isArabic,
                        state.keyword,
                      );
                    } else if (state is SearchError) {
                      return _buildErrorState(
                        isDark,
                        isArabic,
                        state.message,
                        state.isNetworkError,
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
    );
  }

  Widget _buildEmptyState(bool isDark, bool isArabic) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF10B981).withValues(alpha: 0.1),
            ),
            child: const Icon(Icons.search, size: 64, color: Color(0xFF10B981)),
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
          Text(
            'search_empty_subtitle'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState(bool isDark, bool isArabic, String keyword) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.orange.withValues(alpha: 0.1),
            ),
            child: const Icon(Icons.search_off, size: 64, color: Colors.orange),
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
          Text(
            'search_no_results_subtitle'.tr(namedArgs: {'keyword': keyword}),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              color: isDark ? Colors.white60 : Colors.black54,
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
  ) {
    return Center(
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
            onPressed: _performSearch,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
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
    );
  }
}
