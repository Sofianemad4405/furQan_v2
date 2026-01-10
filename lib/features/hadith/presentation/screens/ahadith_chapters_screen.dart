import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/features/hadith/data/models/book_model.dart';
import 'package:furqan/features/hadith/data/models/chapter_model.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_cubit.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_state.dart';
import 'package:furqan/features/hadith/presentation/widgets/ahadith_theme.dart';

/// Screen displaying chapters for a hadith book
class AhadithChaptersScreen extends StatefulWidget {
  final BookModel book;
  final List<Color> gradient;
  final IconData icon;
  final VoidCallback onBack;
  final Function(ChapterModel) onSelect;

  const AhadithChaptersScreen({
    super.key,
    required this.book,
    required this.gradient,
    required this.icon,
    required this.onBack,
    required this.onSelect,
  });

  @override
  State<AhadithChaptersScreen> createState() => _AhadithChaptersScreenState();
}

class _AhadithChaptersScreenState extends State<AhadithChaptersScreen> {
  bool _isLoaded = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isLoaded) {
      _isLoaded = true;
      context.read<AhadithCubit>().loadChapters(widget.book);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = context.locale.languageCode;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          widget.onBack();
        }
      },
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, isDark, locale),
            _buildSearchBar(isDark),
            Expanded(
              child: BlocBuilder<AhadithCubit, AhadithState>(
                builder: (context, state) {
                  if (state is AhadithChaptersLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AhadithTheme.primary,
                      ),
                    );
                  }

                  if (state is AhadithChaptersLoaded) {
                    final filteredChapters = _filterChapters(
                      state.chapters,
                      locale,
                    );
                    if (filteredChapters.isEmpty) {
                      return _buildEmptySearchState(isDark);
                    }
                    return _buildChaptersList(filteredChapters, locale);
                  }

                  if (state is AhadithError) {
                    return _buildErrorWidget(state.message);
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<ChapterModel> _filterChapters(
    List<ChapterModel> chapters,
    String locale,
  ) {
    if (_searchQuery.isEmpty) return chapters;
    return chapters.where((ch) {
      final title = ch.getTitle(locale).toLowerCase();
      return title.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Widget _buildHeader(BuildContext context, bool isDark, String locale) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onBack,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.arrow_back,
                color: isDark ? Colors.white : Colors.black87,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.book.getTitle(locale),
                  style: AhadithTheme.mainFont.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'ahadith_chapters'.tr(),
                  style: AhadithTheme.mainFont.copyWith(
                    fontSize: 12,
                    color: AhadithTheme.textSec,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.08),
          ),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _searchQuery = value),
          style: AhadithTheme.mainFont.copyWith(
            color: isDark ? Colors.white : Colors.black87,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: 'ahadith_search_chapters'.tr(),
            hintStyle: AhadithTheme.mainFont.copyWith(
              color: AhadithTheme.textSec,
              fontSize: 14,
            ),
            prefixIcon: const Icon(
              Icons.search,
              color: AhadithTheme.textSec,
              size: 20,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                    child: const Icon(
                      Icons.close,
                      color: AhadithTheme.textSec,
                      size: 18,
                    ),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptySearchState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: AhadithTheme.textSec.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'ahadith_no_results'.tr(),
            style: AhadithTheme.mainFont.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChaptersList(List<ChapterModel> chapters, String locale) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: chapters.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final chapter = chapters[index];
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return GestureDetector(
          onTap: () => widget.onSelect(chapter),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AhadithTheme.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.05),
              ),
            ),
            child: Row(
              children: [
                // Chapter number
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: widget.gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      '${chapter.chapterId}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Chapter title
                Expanded(
                  child: Text(
                    chapter.getTitle(locale),
                    style: AhadithTheme.mainFont.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Arrow
                Icon(
                  Icons.chevron_right,
                  color: AhadithTheme.textSec,
                  size: 20,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorWidget(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            message.tr(),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () =>
                context.read<AhadithCubit>().loadChapters(widget.book),
            style: ElevatedButton.styleFrom(
              backgroundColor: AhadithTheme.primary,
            ),
            child: Text('common_retry'.tr()),
          ),
        ],
      ),
    );
  }
}
