import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/hadith/domain/entities/book_model.dart';
import 'package:furqan/features/hadith/domain/entities/chapter_model.dart';
import 'package:furqan/features/hadith/domain/entities/hadith_model.dart';
import 'package:furqan/features/hadith/domain/hadith_reading.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_cubit.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_state.dart';
import 'package:furqan/features/hadith/presentation/widgets/ahadith_theme.dart';

import 'hadith_card.dart';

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
  double _arabicFontSize = HadithReading.defaultFontSize;

  @override
  void initState() {
    super.initState();
    _loadFontSize();
  }

  Future<void> _loadFontSize() async {
    final saved = await context.read<HadithReading>().loadFontSize();
    if (mounted) {
      setState(() => _arabicFontSize = saved);
    }
  }

  Future<void> _adjustFontSize(double delta) async {
    final updated = await context.read<HadithReading>().saveFontSize(_arabicFontSize + delta);
    if (mounted) {
      setState(() => _arabicFontSize = updated);
    }
  }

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
          const SizedBox(width: FurqanSpace.lg),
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
                    fontSize: FurqanType.caption,
                    color: AhadithTheme.textSec,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: FurqanSpace.sm),
          Container(
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: locale == 'ar' ? 'تصغير الخط' : 'Decrease font size',
                  icon: Icon(
                    Icons.text_decrease_rounded,
                    size: 18,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: _arabicFontSize > HadithReading.minFontSize
                      ? () => _adjustFontSize(-2)
                      : null,
                ),
                IconButton(
                  tooltip: locale == 'ar' ? 'تكبير الخط' : 'Increase font size',
                  icon: Icon(
                    Icons.text_increase_rounded,
                    size: 18,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: _arabicFontSize < HadithReading.maxFontSize
                      ? () => _adjustFontSize(2)
                      : null,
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
          const SizedBox(height: FurqanSpace.lg),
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
      separatorBuilder: (_, __) => const SizedBox(height: FurqanSpace.md),
      itemBuilder: (context, index) {
        final hadith = hadiths[index];
        return HadithCard(
          hadith: hadith,
          gradient: widget.gradient,
          isDark: isDark,
          bookName: widget.book.name,
          chapterTitle: widget.chapter.getTitle(context.locale.languageCode),
          arabicFontSize: _arabicFontSize,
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
