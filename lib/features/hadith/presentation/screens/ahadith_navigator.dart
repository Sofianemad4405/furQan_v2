import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/glass_widgets.dart';
import 'package:furqan/features/hadith/data/models/book_model.dart';
import 'package:furqan/features/hadith/data/models/chapter_model.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_cubit.dart';
import 'package:furqan/features/hadith/presentation/screens/ahadith_books_screen.dart';
import 'package:furqan/features/hadith/presentation/screens/ahadith_chapters_screen.dart';
import 'package:furqan/features/hadith/presentation/screens/ahadith_list_screen.dart';
import 'package:furqan/features/hadith/presentation/screens/ahadith_search_screen.dart';
import 'package:furqan/features/hadith/presentation/widgets/ahadith_theme.dart';

/// Main navigator for the Ahadith feature
/// Handles navigation between books, chapters, and hadiths screens
class AhadithNavigator extends StatefulWidget {
  final VoidCallback? onBack;

  const AhadithNavigator({super.key, this.onBack});

  @override
  State<AhadithNavigator> createState() => _AhadithNavigatorState();
}

class _AhadithNavigatorState extends State<AhadithNavigator> {
  BookModel? selectedBook;
  ChapterModel? selectedChapter;
  int selectedBookIndex = 0;
  bool isSearching = false;
  bool isLoadingChapters = false;
  bool _skippedChaptersScreen = false;
  final ScrollController _booksScrollController = ScrollController();

  @override
  void dispose() {
    _booksScrollController.dispose();
    super.dispose();
  }

  /// Handle book selection - check if book has only 1 chapter
  Future<void> _handleBookSelection(BookModel book, int index) async {
    setState(() {
      isLoadingChapters = true;
      selectedBook = book;
      selectedBookIndex = index;
    });

    try {
      // Load chapters for the selected book
      final cubit = context.read<AhadithCubit>();
      final chapters = await cubit.repository.getChapters(book.id);

      if (!mounted) return;

      // If only 1 chapter, skip chapters screen and go directly to hadiths
      if (chapters.length == 1) {
        setState(() {
          selectedChapter = chapters.first;
          isLoadingChapters = false;
          _skippedChaptersScreen = true;
        });
      } else {
        // Multiple chapters, show chapters screen
        setState(() {
          isLoadingChapters = false;
          _skippedChaptersScreen = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoadingChapters = false;
        _skippedChaptersScreen = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // 4. Search Screen
    if (isSearching) {
      return AhadithSearchScreen(
        onBack: () => setState(() => isSearching = false),
      );
    }

    // 3. Hadiths List Screen
    if (selectedChapter != null && selectedBook != null) {
      return AhadithListScreen(
        book: selectedBook!,
        chapter: selectedChapter!,
        gradient: AhadithTheme.getGradientForIndex(selectedBookIndex),
        icon: AhadithTheme.getIconForIndex(selectedBookIndex),
        onBack: () => setState(() {
          selectedChapter = null;
          if (_skippedChaptersScreen) {
            selectedBook = null;
            _skippedChaptersScreen = false;
          }
        }),
      );
    }

    // 2. Chapters Screen (skip if only 1 chapter)
    if (selectedBook != null && !isLoadingChapters) {
      return AhadithChaptersScreen(
        book: selectedBook!,
        gradient: AhadithTheme.getGradientForIndex(selectedBookIndex),
        icon: AhadithTheme.getIconForIndex(selectedBookIndex),
        onBack: () => setState(() {
          selectedBook = null;
          selectedChapter = null;
        }),
        onSelect: (chapter) => setState(() {
          selectedChapter = chapter;
          _skippedChaptersScreen = false;
        }),
      );
    }

    // 1. Books Screen
    return Stack(
      children: [
        // Background Pattern
        Positioned.fill(child: CustomPaint(painter: IslamicPatternPainter())),
        AhadithBooksScreen(
          scrollController: _booksScrollController,
          onSelect: _handleBookSelection,
          onSearch: () => setState(() => isSearching = true),
          onBack: widget.onBack,
        ),
        // Loading indicator while checking chapters
        if (isLoadingChapters)
          Container(
            color: Colors.black.withValues(alpha: 0.3),
            child: const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFD97706),
              ),
            ),
          ),
      ],
    );
  }
}
