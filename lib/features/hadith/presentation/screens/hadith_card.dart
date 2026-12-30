import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/features/hadith/domain/entities/hadith_model.dart';
import 'package:furqan/features/hadith/domain/hadith_reading.dart';
import 'package:furqan/features/hadith/presentation/widgets/ahadith_theme.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';

/// Individual hadith card
class HadithCard extends StatefulWidget {
  final HadithModel hadith;
  final List<Color> gradient;
  final bool isDark;
  final String bookName;
  final String chapterTitle;
  final double arabicFontSize;

  const HadithCard({
    super.key,
    required this.hadith,
    required this.gradient,
    required this.isDark,
    required this.bookName,
    required this.chapterTitle,
    required this.arabicFontSize,
  });

  @override
  State<HadithCard> createState() => HadithCardState();
}

class HadithCardState extends State<HadithCard> {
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
      margin: const EdgeInsets.all(FurqanSpace.lg),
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
        borderRadius: BorderRadius.circular(FurqanRadius.lg),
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
                    borderRadius: BorderRadius.circular(FurqanRadius.sm),
                  ),
                  child: Text(
                    '#${widget.hadith.hadithId}',
                    style: const TextStyle(
                      fontSize: FurqanType.caption,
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
                      borderRadius: BorderRadius.circular(FurqanRadius.sm),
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
                const SizedBox(width: FurqanSpace.sm),
                // Short explanation button (Durar as-Saniyyah)
                GestureDetector(
                  onTap: () => _showExplanationSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AhadithTheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(FurqanRadius.sm),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.menu_book_rounded,
                          size: 14,
                          color: AhadithTheme.primary,
                        ),
                        const SizedBox(width: FurqanSpace.xs),
                        Text(
                          isArabicLocale ? 'الشرح' : 'Explain',
                          style: const TextStyle(
                            fontSize: FurqanType.caption,
                            fontWeight: FontWeight.w600,
                            color: AhadithTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: FurqanSpace.sm),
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
                      borderRadius: BorderRadius.circular(FurqanRadius.sm),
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
            padding: const EdgeInsets.all(FurqanSpace.lg),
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
                        fontSize: FurqanType.caption,
                        fontWeight: FontWeight.w600,
                        color: AhadithTheme.primary,
                      ),
                    ),
                    const SizedBox(width: FurqanSpace.xs),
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

  void _showExplanationSheet(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final service = context.read<HadithReading>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: widget.isDark ? AhadithTheme.cardDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.35,
          maxChildSize: 0.85,
          expand: false,
          builder: (_, controller) {
            return FutureBuilder<HadithExplanation?>(
              future: service.fetchExplanation(
                bookId: widget.hadith.bookId,
                hadithId: widget.hadith.hadithId,
                arabicText: widget.hadith.arabic,
              ),
              builder: (context, snapshot) {
                return ListView(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: FurqanSpace.lg),
                    Text(
                      isArabic
                          ? 'تخريج وشرح الحديث #${widget.hadith.hadithId}'
                          : 'Hadith #${widget.hadith.hadithId} Explanation & Grading',
                      style: AhadithTheme.mainFont.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: widget.isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${widget.bookName} · ${widget.chapterTitle}',
                      style: TextStyle(
                        fontSize: FurqanType.caption,
                        color: widget.isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: FurqanSpace.lg),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AhadithTheme.primary,
                          ),
                        ),
                      )
                    else if (snapshot.hasError || snapshot.data == null)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: widget.isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(FurqanRadius.md),
                        ),
                        child: Text(
                          snapshot.hasError
                              ? (isArabic
                                    ? 'تعذّر جلب الشرح من الدرر السنية حالياً. تحقق من الاتصال بالإنترنت أو راجع سياق الباب: ${widget.chapterTitle}.'
                                    : 'Could not load Durar as-Saniyyah notes right now. Check your connection or review the chapter context: ${widget.chapterTitle}.')
                              : (isArabic
                                    ? 'لم نجد في الدرر السنية نتيجة مطابقة لهذا الحديث بشكل موثوق، لذلك لا نعرض حكماً قد يخص حديثاً آخر.'
                                    : 'No reliable Durar as-Saniyyah match was found for this hadith, so no grading is shown rather than one that may belong to a different narration.'),
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.6,
                            color: widget.isDark
                                ? Colors.white70
                                : Colors.black87,
                          ),
                        ),
                      )
                    else ...[
                      if (snapshot.data!.ruling != null)
                        _buildInfoRow(
                          isArabic ? 'حكم المحدث' : 'Grading',
                          snapshot.data!.ruling!,
                          highlight: true,
                        ),
                      if (snapshot.data!.narrator != null)
                        _buildInfoRow(
                          isArabic ? 'الراوي' : 'Narrator',
                          snapshot.data!.narrator!,
                        ),
                      if (snapshot.data!.muhaddith != null)
                        _buildInfoRow(
                          isArabic ? 'المحدث' : 'Scholar',
                          snapshot.data!.muhaddith!,
                        ),
                      if (snapshot.data!.source != null)
                        _buildInfoRow(
                          isArabic ? 'المصدر' : 'Source',
                          snapshot.data!.source!,
                        ),
                      if (snapshot.data!.summary != null)
                        _buildInfoRow(
                          isArabic ? 'الشرح المختصر' : 'Short Explanation',
                          snapshot.data!.summary!,
                        ),
                      const SizedBox(height: FurqanSpace.sm),
                      Text(
                        snapshot.data!.text,
                        style: AhadithTheme.arabicFont.copyWith(
                          fontSize: (widget.arabicFontSize - 2).clamp(16, 26),
                          height: 1.8,
                          color: widget.isDark
                              ? Colors.white.withValues(alpha: 0.9)
                              : Colors.black87,
                        ),
                        textDirection: ui.TextDirection.rtl,
                      ),
                      const SizedBox(height: FurqanSpace.md),
                      Text(
                        isArabic
                            ? 'المصدر: الموسوعة الحديثية (الدرر السنية)'
                            : 'Source: Durar as-Saniyyah Hadith Encyclopedia',
                        style: TextStyle(
                          fontSize: FurqanType.minimum,
                          color: widget.isDark
                              ? Colors.white54
                              : Colors.black45,
                        ),
                      ),
                    ],
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value, {bool highlight = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(FurqanSpace.md),
      decoration: BoxDecoration(
        color: highlight
            ? AhadithTheme.primary.withValues(alpha: 0.12)
            : (widget.isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.grey.shade100),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: FurqanType.minimum,
              fontWeight: FontWeight.w700,
              color: highlight ? AhadithTheme.primary : AhadithTheme.textSec,
            ),
          ),
          const SizedBox(height: FurqanSpace.xs),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              fontWeight: highlight ? FontWeight.w600 : FontWeight.normal,
              color: widget.isDark ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArabicText(BuildContext context) {
    return Text(
      widget.hadith.arabic,
      style: AhadithTheme.arabicFont.copyWith(
        fontSize: widget.arabicFontSize,
        height: 1.85,
        color: widget.isDark ? Colors.white : Colors.black87,
      ),
      textAlign: TextAlign.right,
      textDirection: ui.TextDirection.rtl,
    );
  }

  Widget _buildEnglishText(BuildContext context) {
    final enFontSize = (widget.arabicFontSize * 0.78).clamp(14.0, 24.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.hadith.narratorEn != null &&
            widget.hadith.narratorEn!.isNotEmpty) ...[
          Text(
            widget.hadith.narratorEn!,
            style: TextStyle(
              fontSize: enFontSize,
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.italic,
              color: widget.isDark ? Colors.white70 : Colors.black54,
            ),
            textDirection: ui.TextDirection.ltr,
          ),
          const SizedBox(height: FurqanSpace.sm),
        ],
        Text(
          widget.hadith.textEn ?? '',
          style: TextStyle(
            fontSize: enFontSize,
            color: widget.isDark ? Colors.white70 : Colors.black54,
            height: 1.6,
          ),
          textDirection: ui.TextDirection.ltr,
        ),
      ],
    );
  }
}
