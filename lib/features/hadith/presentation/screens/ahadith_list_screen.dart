import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/hadith/data/models/book_model.dart';
import 'package:furqan/features/hadith/data/models/chapter_model.dart';
import 'package:furqan/features/hadith/data/models/hadith_model.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_cubit.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_state.dart';
import 'package:furqan/features/hadith/presentation/widgets/ahadith_theme.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';

/// Screen displaying hadiths for a chapter
class AhadithListScreen extends StatefulWidget {
  final BookModel book;
  final ChapterModel chapter;
  final List<Color> gradient;
  final IconData icon;
  final VoidCallback onBack;

  const AhadithListScreen({
    super.key,
    required this.book,
    required this.chapter,
    required this.gradient,
    required this.icon,
    required this.onBack,
  });

  @override
  State<AhadithListScreen> createState() => _AhadithListScreenState();
}

class _AhadithListScreenState extends State<AhadithListScreen> {
  bool _isLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isLoaded) {
      _isLoaded = true;
      context.read<AhadithCubit>().loadHadiths(
        book: widget.book,
        chapter: widget.chapter,
      );
    }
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
            Expanded(
              child: BlocBuilder<AhadithCubit, AhadithState>(
                builder: (context, state) {
                  if (state is AhadithHadithsLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AhadithTheme.primary,
                      ),
                    );
                  }

                  if (state is AhadithHadithsLoaded) {
                    if (state.hadiths.isEmpty) {
                      return _buildEmptyState(isDark);
                    }
                    return _buildHadithsList(state.hadiths, isDark);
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

  Widget _buildHeader(BuildContext context, bool isDark, String locale) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          AppBackButton(contained: true, onPressed: widget.onBack),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.chapter.getTitle(locale),
                  style: AhadithTheme.mainFont.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  widget.book.getTitle(locale),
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

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            FlutterIslamicIcons.quran,
            size: 64,
            color: AhadithTheme.textSec.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'ahadith_no_hadiths'.tr(),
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

  Widget _buildHadithsList(List<HadithModel> hadiths, bool isDark) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: hadiths.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final hadith = hadiths[index];
        return index != 12
            ? _HadithCard(
                hadith: hadith,
                gradient: widget.gradient,
                isDark: isDark,
                bookName: widget.book.name,
              )
            : null;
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
            onPressed: () => context.read<AhadithCubit>().loadHadiths(
              book: widget.book,
              chapter: widget.chapter,
            ),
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

/// Individual hadith card
class _HadithCard extends StatefulWidget {
  final HadithModel hadith;
  final List<Color> gradient;
  final bool isDark;
  final String bookName;

  const _HadithCard({
    required this.hadith,
    required this.gradient,
    required this.isDark,
    required this.bookName,
  });

  @override
  State<_HadithCard> createState() => _HadithCardState();
}

class _HadithCardState extends State<_HadithCard> {
  bool _showSecondaryContent = false;
  bool _isMarkedAsRead = false;

  @override
  void initState() {
    super.initState();
    _loadReadState();
  }

  Future<void> _loadReadState() async {
    final isRead = await context.read<UserProgressCubit>().isHadithRead(
      bookName: widget.bookName,
      hadithId: widget.hadith.hadithId,
    );
    if (mounted) {
      setState(() => _isMarkedAsRead = isRead);
    }
  }

  void _copyHadith() {
    final text =
        '''
${widget.hadith.arabic}

${widget.hadith.narratorEn ?? ''}
${widget.hadith.textEn ?? ''}
'''
            .trim();

    Clipboard.setData(ClipboardData(text: text));
    SnackBarHelper.showSnackBarOnce(
      context,
      'ahadith_copied'.tr(),
      content: Text(
        'ahadith_copied'.tr(),
        style: const TextStyle(color: Colors.white),
      ),
      backgroundColor: AhadithTheme.primary,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabicLocale = context.locale.languageCode == 'ar';
    final bool hasEnglish = widget.hadith.hasEnglishTranslation;
    final bool useArabicPrimary = isArabicLocale || !hasEnglish;

    return Container(
      decoration: BoxDecoration(
        color: widget.isDark ? AhadithTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with hadith number
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: widget.isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.black.withValues(alpha: 0.05),
                ),
              ),
            ),
            child: Row(
              children: [
                // Hadith number badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: widget.gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '#${widget.hadith.hadithId}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Spacer(),
                // Mark as read button
                GestureDetector(
                  onTap: () async {
                    if (_isMarkedAsRead) return;

                    await context.read<UserProgressCubit>().recordHadithRead(
                      bookName: widget.bookName,
                      hadithId: widget.hadith.hadithId,
                    );

                    if (mounted) {
                      setState(() => _isMarkedAsRead = true);
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: _isMarkedAsRead
                          ? AhadithTheme.primary
                          : widget.isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _isMarkedAsRead
                          ? Icons.check_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 16,
                      color: _isMarkedAsRead
                          ? Colors.white
                          : widget.isDark
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Copy button
                GestureDetector(
                  onTap: _copyHadith,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: widget.isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.copy_rounded,
                      size: 16,
                      color: widget.isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Primary Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: useArabicPrimary
                ? _buildArabicText(context)
                : _buildEnglishText(context),
          ),

          // Toggle secondary button
          if (hasEnglish) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: widget.isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.05),
                  ),
                ),
              ),
              child: GestureDetector(
                onTap: () => setState(
                  () => _showSecondaryContent = !_showSecondaryContent,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _showSecondaryContent
                          ? (useArabicPrimary
                                ? 'ahadith_hide_translation'.tr()
                                : 'Hide Arabic')
                          : (useArabicPrimary
                                ? 'ahadith_show_translation'.tr()
                                : 'Show Arabic'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AhadithTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      _showSecondaryContent
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AhadithTheme.primary,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),

            // Secondary Content (expandable)
            if (_showSecondaryContent)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                width: double.infinity,
                child: useArabicPrimary
                    ? _buildEnglishText(context)
                    : _buildArabicText(context),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildArabicText(BuildContext context) {
    return Text(
      widget.hadith.arabic,
      style: AhadithTheme.arabicFont.copyWith(
        fontSize: 18,
        height: 1.8,
        color: widget.isDark ? Colors.white : Colors.black87,
      ),
      textAlign: TextAlign.right,
      textDirection: ui.TextDirection.rtl,
    );
  }

  Widget _buildEnglishText(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.hadith.narratorEn != null &&
            widget.hadith.narratorEn!.isNotEmpty) ...[
          Text(
            widget.hadith.narratorEn!,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.italic,
              color: widget.isDark ? Colors.white70 : Colors.black54,
            ),
            textDirection: ui.TextDirection.ltr,
          ),
          const SizedBox(height: 8),
        ],
        Text(
          widget.hadith.textEn ?? '',
          style: TextStyle(
            fontSize: 14,
            color: widget.isDark ? Colors.white70 : Colors.black54,
            height: 1.6,
          ),
          textDirection: ui.TextDirection.ltr,
        ),
      ],
    );
  }
}
