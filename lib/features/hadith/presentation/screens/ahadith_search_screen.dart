import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:async';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/hadith/domain/entities/book_model.dart';
import 'package:furqan/features/hadith/domain/entities/hadith_model.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_cubit.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_state.dart';
import 'package:furqan/features/hadith/presentation/widgets/hadith_search_card.dart';

class AhadithSearchScreen extends StatefulWidget {
  final VoidCallback onBack;

  const AhadithSearchScreen({super.key, required this.onBack});

  @override
  State<AhadithSearchScreen> createState() => _AhadithSearchScreenState();
}

class _AhadithSearchScreenState extends State<AhadithSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounce;
  int? _filterBookId;
  List<BookModel> _allBooks = [];

  @override
  void initState() {
    super.initState();
    _searchFocusNode.requestFocus();
    _loadBooks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _loadBooks() async {
    final books = await context.read<AhadithCubit>().repository.getAllBooks();
    setState(() {
      _allBooks = books;
    });
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (query.trim().length >= 2) {
        context.read<AhadithCubit>().searchHadiths(
          query: query.trim(),
          bookId: _filterBookId,
        );
      }
    });

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: isDark
          ? FurqanColors.night
          : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(isDark, isArabic, isLandscape),
            _buildFilterRow(isDark, isArabic, isLandscape),
            Expanded(
              child: _buildResultsContent(isDark, isArabic, isLandscape),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark, bool isArabic, bool isLandscape) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: isLandscape ? 4 : 8,
      ),
      child: Row(
        children: [
          AppBackButton(onPressed: widget.onBack, size: isLandscape ? 18 : 20),
          SizedBox(width: isLandscape ? 8 : 8),
          Expanded(
            child: Container(
              height: isLandscape ? 40 : 48,
              decoration: BoxDecoration(
                color: isDark ? FurqanColors.nightRaised : Colors.white,
                borderRadius: BorderRadius.circular(FurqanRadius.md),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : const Color(0xFFD97706).withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: FurqanSpace.md),
                  Icon(
                    Icons.search,
                    color: const Color(0xFFD97706),
                    size: isLandscape ? 18 : 20,
                  ),
                  const SizedBox(width: FurqanSpace.md),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      onChanged: _onSearchChanged,
                      textInputAction: TextInputAction.search,
                      style: TextStyle(
                        fontSize: isLandscape ? 13 : 14,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      decoration: InputDecoration(
                        filled: false,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        hintText: 'ahadith_search_hint'.tr(),
                        hintStyle: TextStyle(
                          fontSize: isLandscape ? 13 : 14,
                          color: isDark ? Colors.white38 : Colors.grey.shade400,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: Icon(Icons.close, size: isLandscape ? 16 : 18),
                      padding: isLandscape ? EdgeInsets.zero : null,
                      constraints: isLandscape ? const BoxConstraints() : null,
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    ),
                  if (isLandscape) const SizedBox(width: FurqanSpace.sm),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow(bool isDark, bool isArabic, bool isLandscape) {
    if (_allBooks.isEmpty) return const SizedBox.shrink();

    return Container(
      height: isLandscape ? 32 : 40,
      margin: EdgeInsets.only(bottom: isLandscape ? 4 : 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _allBooks.length + 1,
        itemBuilder: (context, index) {
          final isAll = index == 0;
          final book = isAll ? null : _allBooks[index - 1];
          final isSelected = isAll
              ? _filterBookId == null
              : _filterBookId == book?.id;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              padding: isLandscape
                  ? const EdgeInsets.symmetric(horizontal: 4)
                  : null,
              label: Text(
                isAll
                    ? 'ahadith_all_books'.tr()
                    : book!.getTitle(isArabic ? 'ar' : 'en'),
                style: TextStyle(
                  fontFamily: FurqanType.arabicFamily,
                  fontSize: isLandscape ? 11 : 12,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? Colors.white70 : Colors.black87),
                ),
              ),
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.white,
              selectedColor: const Color(0xFFD97706),
              onSelected: (selected) {
                setState(() {
                  _filterBookId = isAll ? null : (selected ? book?.id : null);
                });
                if (_searchController.text.trim().length >= 2) {
                  context.read<AhadithCubit>().searchHadiths(
                    query: _searchController.text.trim(),
                    bookId: _filterBookId,
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultsContent(bool isDark, bool isArabic, bool isLandscape) {
    return BlocBuilder<AhadithCubit, AhadithState>(
      builder: (context, state) {
        if (state is AhadithSearching) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 80,
                  height: 80,
                  child: Icon(Icons.search),
                ),
                const SizedBox(height: FurqanSpace.lg),
                Text(
                  'ahadith_searching'.tr(),
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black54,
                    fontSize: 14,
                    fontFamily: isArabic ? FurqanType.arabicFamily : null,
                  ),
                ),
              ],
            ),
          );
        }

        if (state is AhadithSearchResults) {
          if (state.results.isEmpty) {
            return _buildEmptyResults(isDark, isArabic, isLandscape);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(FurqanSpace.lg),
            itemCount: state.results.length,
            itemBuilder: (context, index) {
              final hadith = state.results[index];
              final book = _allBooks.firstWhere(
                (b) => b.id == hadith.bookId,
                orElse: () => BookModel(
                  id: hadith.bookId,
                  name: '',
                  titleAr: '',
                  titleEn: '',
                  hadithCount: 0,
                ),
              );
              return HadithSearchCard(
                hadith: hadith,
                book: book,
                isDark: isDark,
                searchQuery: _searchController.text.trim(),
                onTap: () =>
                    _showHadithDetail(context, hadith, book, isDark, isArabic),
              );
            },
          );
        }

        if (_searchController.text.trim().length < 2) {
          return SingleChildScrollView(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.3,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search,
                      size: 64,
                      color: isDark
                          ? Colors.white10
                          : Colors.black.withValues(alpha: 0.05),
                    ),
                    const SizedBox(height: FurqanSpace.lg),
                    Text(
                      'ahadith_search_hint'.tr(),
                      style: TextStyle(
                        color: isDark ? Colors.white38 : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  void _showHadithDetail(
    BuildContext context,
    HadithModel hadith,
    BookModel book,
    bool isDark,
    bool isArabic,
  ) {
    final bookName = book.getTitle(isArabic ? 'ar' : 'en');

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1a1a2e) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: FurqanSpace.md),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: FurqanSpace.lg),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFD97706), Color(0xFFB45309)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          hadith.idInBook.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: FurqanSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bookName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: isArabic
                                  ? FurqanType.arabicFamily
                                  : null,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          Text(
                            'hadith_number'.tr(
                              namedArgs: {'number': hadith.idInBook.toString()},
                            ),
                            style: TextStyle(
                              fontSize: FurqanType.caption,
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: FurqanSpace.lg),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(FurqanSpace.lg),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : const Color(0xFFD97706).withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(FurqanRadius.md),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.1)
                                : const Color(
                                    0xFFD97706,
                                  ).withValues(alpha: 0.1),
                          ),
                        ),
                        child: Text(
                          hadith.arabic,
                          textAlign: TextAlign.right,
                          textDirection: ui.TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: FurqanType.stat,
                            height: 1.8,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                      if (hadith.hasEnglishTranslation) ...[
                        const SizedBox(height: FurqanSpace.lg),
                        Container(
                          padding: const EdgeInsets.all(FurqanSpace.lg),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.03)
                                : Colors.grey.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(FurqanRadius.md),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (hadith.narratorEn != null &&
                                  hadith.narratorEn!.isNotEmpty)
                                Text(
                                  hadith.narratorEn!,
                                  style: TextStyle(
                                    fontSize: FurqanType.label,
                                    fontStyle: FontStyle.italic,
                                    color: isDark
                                        ? Colors.white60
                                        : Colors.black54,
                                  ),
                                  textDirection: ui.TextDirection.ltr,
                                ),
                              if (hadith.textEn != null &&
                                  hadith.textEn!.isNotEmpty) ...[
                                const SizedBox(height: FurqanSpace.sm),
                                Text(
                                  hadith.textEn!,
                                  style: TextStyle(
                                    fontSize: FurqanType.body,
                                    height: 1.6,
                                    color: isDark
                                        ? Colors.white70
                                        : Colors.black87,
                                  ),
                                  textDirection: ui.TextDirection.ltr,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: FurqanSpace.xl),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyResults(bool isDark, bool isArabic, bool isLandscape) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(FurqanSpace.xl),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark ? FurqanColors.nightRaised : Colors.white,
            borderRadius: BorderRadius.circular(FurqanRadius.xl),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : const Color(0xFFD97706).withValues(alpha: 0.1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(isLandscape ? 24 : 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD97706).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.search_off_rounded,
                    size: 48,
                    color: Color(0xFFD97706),
                  ),
                ),
                const SizedBox(height: FurqanSpace.xl),
                Text(
                  'ahadith_no_results'.tr(),
                  style: TextStyle(
                    fontSize: FurqanType.stat,
                    fontWeight: FontWeight.bold,
                    fontFamily: isArabic ? FurqanType.arabicFamily : null,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: FurqanSpace.md),
                Text(
                  'ahadith_no_results_subtitle'.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: isArabic ? FurqanType.arabicFamily : null,
                    color: isDark ? Colors.white38 : Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
