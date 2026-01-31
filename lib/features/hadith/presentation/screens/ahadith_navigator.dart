import 'package:flutter/material.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/glass_widgets.dart';
import 'package:furqan/features/hadith/data/models/book_model.dart';
import 'package:furqan/features/hadith/data/models/chapter_model.dart';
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
        onBack: () => setState(() => selectedChapter = null),
      );
    }

    // 2. Chapters Screen
    if (selectedBook != null) {
      return AhadithChaptersScreen(
        book: selectedBook!,
        gradient: AhadithTheme.getGradientForIndex(selectedBookIndex),
        icon: AhadithTheme.getIconForIndex(selectedBookIndex),
        onBack: () => setState(() => selectedBook = null),
        onSelect: (chapter) => setState(() => selectedChapter = chapter),
      );
    }

    // 1. Books Screen
    return Stack(
      children: [
        // Background Pattern
        Positioned.fill(child: CustomPaint(painter: IslamicPatternPainter())),
        AhadithBooksScreen(
          onSelect: (book, index) {
            setState(() {
              selectedBook = book;
              selectedBookIndex = index;
            });
          },
          onSearch: () => setState(() => isSearching = true),
          onBack: widget.onBack,
        ),
      ],
    );
  }
}
