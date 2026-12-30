import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:developer';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/hadith/domain/entities/book_model.dart';
import 'package:furqan/features/hadith/domain/entities/chapter_model.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_cubit.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_state.dart';
import 'package:furqan/features/hadith/presentation/widgets/ahadith_theme.dart';
import 'package:furqan/core/utils/arabic_normalizer.dart';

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
      log("yabdany");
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
                    if (state.chapters.isEmpty) {
                      return _buildEmptyState(isDark);
                    }
                    final filteredChapters = _filterChapters(
                      state.chapters,
                      locale,
                    );
                    if (filteredChapters.isEmpty) {
                      return _buildEmptySearchState(isDark);
                    }
                    return _buildChaptersList(
                      filteredChapters,
                      locale,
                      widget.book.id,
                    );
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
          AppBackButton(contained: true, onPressed: widget.onBack),
          const SizedBox(width: FurqanSpace.lg),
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
                    fontSize: FurqanType.caption,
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
          const SizedBox(height: FurqanSpace.lg),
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

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.menu_book_rounded,
            size: 64,
            color: AhadithTheme.textSec.withValues(alpha: 0.5),
          ),
          const SizedBox(height: FurqanSpace.lg),
          Text(
            'No chapters found',
            style: AhadithTheme.mainFont.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: FurqanSpace.sm),
          Text(
            'This book might still be importing...',
            style: AhadithTheme.mainFont.copyWith(
              fontSize: 14,
              color: AhadithTheme.textSec,
            ),
          ),
          const SizedBox(height: FurqanSpace.xl),
          ElevatedButton.icon(
            onPressed: () =>
                context.read<AhadithCubit>().loadChapters(widget.book),
            icon: const Icon(Icons.refresh),
            label: Text('common_refresh'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AhadithTheme.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChaptersList(
    List<ChapterModel> chapters,
    String locale,
    int key,
  ) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: chapters.length,
      key: PageStorageKey('ahadith_chapters_list $key'),
      separatorBuilder: (_, __) => const SizedBox(height: FurqanSpace.sm),
      itemBuilder: (context, index) {
        final chapter = chapters[index];
        final isDark = Theme.of(context).brightness == Brightness.dark;

        final title = chapter.getTitle(locale);
        final isArabic = ArabicNormalizer.containsArabic(title);

        return GestureDetector(
          onTap: () => widget.onSelect(chapter),
          child: Container(
            padding: const EdgeInsets.all(FurqanSpace.lg),
            decoration: BoxDecoration(
              color: isDark ? AhadithTheme.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(FurqanRadius.lg),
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
                const SizedBox(width: FurqanSpace.md),
                // Chapter title
                Expanded(
                  child: Text(
                    title,
                    style: AhadithTheme.mainFont.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : Colors.black87,
                      fontFamily: isArabic ? 'Uthmanic' : null,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textDirection: isArabic
                        ? ui.TextDirection.rtl
                        : ui.TextDirection.ltr,
                  ),
                ),
                // Arrow
                const Icon(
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
          const SizedBox(height: FurqanSpace.lg),
          Text(
            message.tr(),
            style: const TextStyle(fontSize: FurqanType.caption, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: FurqanSpace.lg),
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
