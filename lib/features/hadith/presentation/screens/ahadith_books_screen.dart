import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/features/hadith/data/models/book_model.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_cubit.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_state.dart';
import 'package:furqan/features/hadith/presentation/widgets/ahadith_theme.dart';

/// Screen displaying all hadith books/collections in a grid layout
class AhadithBooksScreen extends StatefulWidget {
  final Function(BookModel, int) onSelect;
  final VoidCallback onSearch;
  final VoidCallback? onBack;

  const AhadithBooksScreen({
    super.key,
    required this.onSelect,
    required this.onSearch,
    this.onBack,
  });

  @override
  State<AhadithBooksScreen> createState() => _AhadithBooksScreenState();
}

class _AhadithBooksScreenState extends State<AhadithBooksScreen> {
  bool _isLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isLoaded) {
      _isLoaded = true;
      context.read<AhadithCubit>().loadBooks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = context.locale.languageCode;

    return SafeArea(
      child: Column(
        children: [
          _buildHeader(context, isDark),
          Expanded(
            child: BlocBuilder<AhadithCubit, AhadithState>(
              builder: (context, state) {
                if (state is AhadithBooksLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AhadithTheme.primary,
                    ),
                  );
                }

                if (state is AhadithBooksLoaded) {
                  return _buildBooksGrid(state.books, locale);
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
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          if (widget.onBack != null) ...[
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
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ahadith_title'.tr(),
                  style: AhadithTheme.mainFont.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  'ahadith_subtitle'.tr(),
                  style: AhadithTheme.mainFont.copyWith(
                    fontSize: 12,
                    color: AhadithTheme.textSec,
                  ),
                ),
              ],
            ),
          ),
          // Search Button
          GestureDetector(
            onTap: widget.onSearch,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFD97706).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFD97706).withValues(alpha: 0.2),
                ),
              ),
              child: const Icon(
                Icons.search_rounded,
                color: Color(0xFFD97706),
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBooksGrid(List<BookModel> books, String locale) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = constraints.maxWidth > constraints.maxHeight;
        final crossAxisCount = isLandscape ? 4 : 2;
        final childAspectRatio = isLandscape ? 1.2 : 1.0;
        final spacing = isLandscape ? 10.0 : 12.0;
        final padding = isLandscape ? 12.0 : 16.0;

        return GridView.builder(
          padding: EdgeInsets.fromLTRB(padding, padding, padding, 100),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: childAspectRatio,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
          ),
          itemCount: books.length,
          itemBuilder: (context, index) {
            final book = books[index];
            final gradient = AhadithTheme.getGradientForBook(book.id);
            final icon = AhadithTheme.getIconForBook(book.id);

            return _BookCard(
              book: book,
              gradient: gradient,
              icon: icon,
              locale: locale,
              isCompact: isLandscape,
              onTap: () => widget.onSelect(book, index),
            );
          },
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
            'ahadith_error_loading'.tr(),
            style: AhadithTheme.mainFont.copyWith(
              fontSize: 16,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message.tr(),
            style: AhadithTheme.mainFont.copyWith(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.read<AhadithCubit>().loadBooks(),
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

/// Individual book card
class _BookCard extends StatelessWidget {
  final BookModel book;
  final List<Color> gradient;
  final IconData icon;
  final String locale;
  final VoidCallback onTap;
  final bool isCompact;

  const _BookCard({
    required this.book,
    required this.gradient,
    required this.icon,
    required this.locale,
    required this.onTap,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    // Compact sizing for landscape
    final borderRadius = isCompact ? 16.0 : 20.0;
    final padding = isCompact ? 12.0 : 16.0;
    final iconContainerSize = isCompact ? 32.0 : 40.0;
    final iconSize = isCompact ? 16.0 : 20.0;
    final titleFontSize = isCompact ? 12.0 : 14.0;
    final countFontSize = isCompact ? 9.0 : 10.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Background Icon
            Positioned(
              right: isCompact ? -15 : -20,
              bottom: isCompact ? -15 : -20,
              child: Icon(
                icon,
                size: isCompact ? 70 : 100,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),

            // Content
            Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon container
                  Container(
                    width: iconContainerSize,
                    height: iconContainerSize,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(isCompact ? 10 : 12),
                    ),
                    child: Center(
                      child: Icon(icon, size: iconSize, color: Colors.white),
                    ),
                  ),

                  const Spacer(),

                  // Title
                  Text(
                    book.getTitle(locale),
                    style: AhadithTheme.mainFont.copyWith(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: isCompact ? 6 : 8),

                  // Hadith count
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 6 : 8,
                      vertical: isCompact ? 3 : 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.format_list_numbered_rounded,
                          size: isCompact ? 10 : 12,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                        SizedBox(width: isCompact ? 3 : 4),
                        Flexible(
                          child: Text(
                            '${book.hadithCount} ${'ahadith_hadiths'.tr()}',
                            style: AhadithTheme.mainFont.copyWith(
                              fontSize: countFontSize,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
