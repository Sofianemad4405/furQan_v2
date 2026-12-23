import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/hadith/domain/entities/book_model.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_cubit.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_state.dart';
import 'package:furqan/features/hadith/presentation/widgets/ahadith_theme.dart';

/// Inline localization for ahadith download feature
/// This keeps translations in-code so changes are tracked in patches
class _AhadithStrings {
  static String downloadTitle(String locale) => locale == 'ar'
      ? 'تحميل قاعدة بيانات الأحاديث'
      : 'Download Ahadith Database';

  static String downloadDesc(String locale) => locale == 'ar'
      ? 'للوصول إلى مجموعة الأحاديث الكاملة بدون إنترنت، يلزم تحميل قاعدة البيانات لمرة واحدة (~118 ميجابايت).'
      : 'To access the complete Ahadith collection offline, a one-time database download is required (~118MB).';

  static String downloadBtn(String locale) =>
      locale == 'ar' ? 'تحميل الآن' : 'Download Now';

  static String downloading(String locale) => locale == 'ar'
      ? 'جاري تحميل قاعدة البيانات...'
      : 'Downloading Database...';

  static String downloadFailed(String locale) =>
      locale == 'ar' ? 'فشل التحميل' : 'Download Failed';

  static String noBooks(String locale) =>
      locale == 'ar' ? 'لم يتم العثور على كتب' : 'No books found';

  static String noBooksHint(String locale) => locale == 'ar'
      ? 'يرجى الانتظار قليلاً ثم حاول التحديث'
      : 'Please wait a moment and try refreshing';
}

/// Screen displaying all hadith books/collections in a grid layout
class AhadithBooksScreen extends StatefulWidget {
  final ScrollController? scrollController;
  final Function(BookModel, int) onSelect;
  final VoidCallback onSearch;
  final VoidCallback? onBack;

  const AhadithBooksScreen({
    super.key,
    this.scrollController,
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
      context.read<AhadithCubit>().init();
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
                if (state is AhadithDownloadRequired) {
                  return _buildDownloadLandingPage(context);
                }

                if (state is AhadithDownloading) {
                  return _buildDownloadingPage(context, state.progress);
                }

                if (state is AhadithDownloadError) {
                  return _buildDownloadErrorWidget(context, state.message);
                }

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

  Widget _buildDownloadLandingPage(BuildContext context) {
    final locale = context.locale.languageCode;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.download_rounded,
              size: 80,
              color: AhadithTheme.primary,
            ),
            const SizedBox(height: FurqanSpace.xl),
            Text(
              _AhadithStrings.downloadTitle(locale),
              style: AhadithTheme.mainFont.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: FurqanSpace.lg),
            Text(
              _AhadithStrings.downloadDesc(locale),
              style: AhadithTheme.mainFont.copyWith(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: FurqanSpace.xxl),
            ElevatedButton.icon(
              onPressed: () => context.read<AhadithCubit>().downloadDatabase(),
              icon: const Icon(Icons.cloud_download),
              label: Text(
                _AhadithStrings.downloadBtn(locale),
                style: const TextStyle(fontFamily: FurqanType.arabicFamily),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AhadithTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                textStyle: AhadithTheme.mainFont.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(FurqanRadius.lg),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDownloadingPage(BuildContext context, double progress) {
    final locale = context.locale.languageCode;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AhadithTheme.primary),
            const SizedBox(height: FurqanSpace.xl),
            Text(
              _AhadithStrings.downloading(locale),
              style: AhadithTheme.mainFont.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: FurqanSpace.lg),
            LinearProgressIndicator(
              value: progress,
              color: AhadithTheme.primary,
              backgroundColor: AhadithTheme.primary.withValues(alpha: 0.2),
            ),
            const SizedBox(height: FurqanSpace.sm),
            Text(
              '${(progress * 100).toStringAsFixed(1)}%',
              style: AhadithTheme.mainFont.copyWith(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDownloadErrorWidget(BuildContext context, String message) {
    final locale = context.locale.languageCode;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: FurqanSpace.lg),
            Text(
              _AhadithStrings.downloadFailed(locale),
              style: AhadithTheme.mainFont.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: FurqanSpace.sm),
            Text(
              message,
              style: AhadithTheme.mainFont.copyWith(
                fontSize: 14,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: FurqanSpace.xl),
            ElevatedButton(
              onPressed: () => context.read<AhadithCubit>().downloadDatabase(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AhadithTheme.primary,
                foregroundColor: Colors.white,
              ),
              child: Text('common_retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          if (widget.onBack != null) ...[
            AppBackButton(contained: true, onPressed: widget.onBack),
            const SizedBox(width: FurqanSpace.lg),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ahadith_books_title'.tr(),
                  style: AhadithTheme.mainFont.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  'ahadith_subtitle'.tr(),
                  style: AhadithTheme.mainFont.copyWith(
                    fontSize: FurqanType.caption,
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
                borderRadius: BorderRadius.circular(FurqanRadius.md),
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
    if (books.isEmpty) {
      return _buildEmptyState();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = constraints.maxWidth > constraints.maxHeight;
        final crossAxisCount = isLandscape ? 4 : 2;
        final childAspectRatio = isLandscape ? 1.2 : 1.0;
        final spacing = isLandscape ? 10.0 : 12.0;
        final padding = isLandscape ? 12.0 : 16.0;

        return GridView.builder(
          controller: widget.scrollController,
          padding: EdgeInsets.fromLTRB(padding, padding, padding, 100),
          key: const PageStorageKey('ahadith_books_grid'),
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

  Widget _buildEmptyState() {
    final locale = context.locale.languageCode;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.menu_book_rounded, size: 64, color: Colors.grey),
          const SizedBox(height: FurqanSpace.lg),
          Text(
            _AhadithStrings.noBooks(locale),
            style: AhadithTheme.mainFont.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black87,
            ),
          ),
          const SizedBox(height: FurqanSpace.sm),
          Text(
            _AhadithStrings.noBooksHint(locale),
            style: AhadithTheme.mainFont.copyWith(
              fontSize: 14,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: FurqanSpace.xl),
          ElevatedButton.icon(
            onPressed: () => context.read<AhadithCubit>().loadBooks(),
            icon: const Icon(Icons.refresh),
            label: Text('common_refresh'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AhadithTheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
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
            'ahadith_error_loading'.tr(),
            style: AhadithTheme.mainFont.copyWith(
              fontSize: 16,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black87,
            ),
          ),
          const SizedBox(height: FurqanSpace.sm),
          Text(
            message.tr(),
            style: AhadithTheme.mainFont.copyWith(
              fontSize: FurqanType.caption,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: FurqanSpace.lg),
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
                      borderRadius: BorderRadius.circular(FurqanRadius.sm),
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
