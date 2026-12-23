import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'dart:ui' as ui;
import 'package:furqan/features/hadith/domain/entities/hadith_model.dart';
import 'package:furqan/features/hadith/domain/entities/book_model.dart';

/// Card widget for displaying Hadith search results inside the Hadith feature
class HadithSearchCard extends StatefulWidget {
  final HadithModel hadith;
  final BookModel? book;
  final bool isDark;
  final VoidCallback onTap;
  final String? searchQuery;
  final bool isCompact;

  const HadithSearchCard({
    super.key,
    required this.hadith,
    this.book,
    required this.isDark,
    required this.onTap,
    this.searchQuery,
    this.isCompact = false,
  });

  @override
  State<HadithSearchCard> createState() => _HadithSearchCardState();
}

class _HadithSearchCardState extends State<HadithSearchCard> {
  bool _isMarkedAsRead = false;
  bool _showSecondaryContent = false;

  @override
  void initState() {
    super.initState();
    _loadReadState();
  }

  String get _bookKey => widget.book?.name ?? 'book_${widget.hadith.bookId}';

  Future<void> _loadReadState() async {
    final isRead = await context.read<UserProgressCubit>().isHadithRead(
      bookName: _bookKey,
      hadithId: widget.hadith.hadithId,
    );
    if (mounted) {
      setState(() => _isMarkedAsRead = isRead);
    }
  }

  /// Get the book name for display
  String _getBookName(String locale) {
    if (widget.book != null) {
      return widget.book!.getTitle(locale);
    }
    // Fallback to book ID mapping
    return _getBookNameById(widget.hadith.bookId, locale);
  }

  /// Get book name by ID (fallback)
  String _getBookNameById(int bookId, String locale) {
    final Map<int, Map<String, String>> bookNames = {
      1: {'ar': 'صحيح البخاري', 'en': 'Sahih al-Bukhari'},
      2: {'ar': 'صحيح مسلم', 'en': 'Sahih Muslim'},
      3: {'ar': 'جامع الترمذي', 'en': 'Jami` at-Tirmidhi'},
      4: {'ar': 'سنن أبي داود', 'en': 'Sunan Abi Dawud'},
      5: {'ar': 'سنن النسائي', 'en': 'Sunan an-Nasa\'i'},
      6: {'ar': 'سنن ابن ماجه', 'en': 'Sunan Ibn Majah'},
      7: {'ar': 'موطأ مالك', 'en': 'Muwatta Malik'},
      8: {'ar': 'مسند أحمد', 'en': 'Musnad Ahmad'},
      9: {'ar': 'سنن الدارمي', 'en': 'Sunan ad-Darimi'},
    };
    final names = bookNames[bookId];
    if (names != null) {
      return locale == 'ar' ? names['ar']! : names['en']!;
    }
    return 'Unknown Collection';
  }

  /// Builds a RichText widget with the search query highlighted
  Widget _buildHighlightedText(
    String text,
    TextStyle baseStyle, {
    bool isRtl = false,
  }) {
    final query = widget.searchQuery;
    if (query == null || query.isEmpty) {
      return Text(
        text,
        textAlign: isRtl ? TextAlign.right : TextAlign.left,
        textDirection: isRtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
        style: baseStyle,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
      );
    }

    final List<TextSpan> spans = [];
    final lowerText = text.toLowerCase();

    // Support normalized search highlighting
    // Since we don't have the original indices of normalized matches easily,
    // we use a simple approach for now, but we should ideally normalize both for comparison.
    // For now, use the same simple logic as before but maybe more robust.
    final lowerQuery = query.toLowerCase();
    int start = 0;

    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index == -1) {
        // Add remaining text
        if (start < text.length) {
          spans.add(TextSpan(text: text.substring(start), style: baseStyle));
        }
        break;
      }

      // Add text before match
      if (index > start) {
        spans.add(
          TextSpan(text: text.substring(start, index), style: baseStyle),
        );
      }

      // Add highlighted match
      spans.add(
        TextSpan(
          text: text.substring(index, index + query.length),
          style: baseStyle.copyWith(
            backgroundColor: FurqanColors.emeraldBright.withValues(alpha: 0.3),
            color: widget.isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

      start = index + query.length;
    }

    return RichText(
      textAlign: isRtl ? TextAlign.right : TextAlign.left,
      textDirection: isRtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      text: TextSpan(children: spans),
      maxLines: 4,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildReadStatusIndicator(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: () async {
        if (_isMarkedAsRead) return;

        await context.read<UserProgressCubit>().recordHadithRead(
          bookName: _bookKey,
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
              ? FurqanColors.emeraldBright
              : widget.isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(FurqanRadius.sm),
          border: Border.all(
            color: _isMarkedAsRead
                ? FurqanColors.emerald
                : widget.isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.grey.shade300,
          ),
        ),
        child: Icon(
          _isMarkedAsRead
              ? Icons.check_rounded
              : Icons.check_circle_outline_rounded,
          size: 16,
          color: _isMarkedAsRead
              ? Colors.white
              : widget.isDark
              ? Colors.white38
              : Colors.grey.shade400,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    if (widget.isCompact) {
      return _buildCompactCard(isArabic);
    }
    return _buildFullCard(isArabic);
  }

  /// Compact card for landscape mode
  Widget _buildCompactCard(bool isArabic) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: widget.isDark ? FurqanColors.nightRaised : Colors.white,
          borderRadius: BorderRadius.circular(FurqanRadius.md),
          border: Border.all(
            color: widget.isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFFD97706).withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          children: [
            // Hadith number circle
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFD97706), Color(0xFFB45309)],
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  widget.hadith.idInBook.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _getBookName(isArabic ? 'ar' : 'en'),
                    style: TextStyle(
                      fontSize: FurqanType.label,
                      fontWeight: FontWeight.bold,
                      fontFamily: isArabic ? FurqanType.arabicFamily : null,
                      color: widget.isDark ? Colors.white : Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: FurqanSpace.xxs),
                  Text(
                    'hadith_number'.tr(
                      namedArgs: {'number': widget.hadith.idInBook.toString()},
                    ),
                    style: TextStyle(
                      fontSize: 10,
                      fontFamily: isArabic ? FurqanType.arabicFamily : null,
                      color: widget.isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: FurqanSpace.sm),
            _buildReadStatusIndicator(context, widget.isDark),
            const SizedBox(width: FurqanSpace.sm),
            // Icon
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFD97706).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  FlutterIslamicIcons.quran,
                  color: Color(0xFFD97706),
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Full card for portrait mode
  Widget _buildFullCard(bool isArabic) {
    // Determine if English translation is available and valid
    final bool hasEnglish = widget.hadith.hasEnglishTranslation;
    // We show Arabic as primary if the app is in Arabic mode OR if English is missing
    final bool useArabicPrimary = isArabic || !hasEnglish;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: widget.isDark ? FurqanColors.nightRaised : Colors.white,
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          border: Border.all(
            color: widget.isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFFD97706).withValues(alpha: 0.1),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD97706).withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(FurqanSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with Book info and Hadith number
              Row(
                children: [
                  // Hadith number circle
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFD97706), Color(0xFFB45309)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        widget.hadith.idInBook.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: FurqanType.caption,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: FurqanSpace.md),
                  // Book info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getBookName(isArabic ? 'ar' : 'en'),
                          style: TextStyle(
                            fontSize: FurqanType.body,
                            fontWeight: FontWeight.bold,
                            fontFamily: isArabic
                                ? FurqanType.arabicFamily
                                : null,
                            color: widget.isDark
                                ? Colors.white
                                : Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'hadith_number'.tr(
                            namedArgs: {
                              'number': widget.hadith.idInBook.toString(),
                            },
                          ),
                          style: TextStyle(
                            fontSize: FurqanType.minimum,
                            fontFamily: isArabic
                                ? FurqanType.arabicFamily
                                : null,
                            color: widget.isDark
                                ? Colors.white60
                                : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildReadStatusIndicator(context, widget.isDark),
                  const SizedBox(width: FurqanSpace.sm),
                  // Hadith icon badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD97706).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(FurqanRadius.md),
                      border: Border.all(
                        color: const Color(0xFFD97706).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          FlutterIslamicIcons.quran,
                          color: Color(0xFFD97706),
                          size: 14,
                        ),
                        const SizedBox(width: FurqanSpace.xs),
                        Text(
                          'hadith'.tr(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            fontFamily: isArabic
                                ? FurqanType.arabicFamily
                                : null,
                            color: const Color(0xFFD97706),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FurqanSpace.md),

              // Primary Content
              useArabicPrimary ? _buildArabicContent() : _buildEnglishContent(),

              // Toggle Button
              // Only modify display if we actually have English to toggle TO or FROM.
              if (hasEnglish) ...[
                const SizedBox(height: FurqanSpace.sm),
                Center(
                  child: InkWell(
                    onTap: () => setState(
                      () => _showSecondaryContent = !_showSecondaryContent,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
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
                              color: Color(0xFFD97706),
                              fontSize: FurqanType.caption,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: FurqanSpace.xs),
                          Icon(
                            _showSecondaryContent
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: const Color(0xFFD97706),
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Secondary Content
                if (_showSecondaryContent) ...[
                  const SizedBox(height: FurqanSpace.xs),
                  useArabicPrimary
                      ? _buildEnglishContent()
                      : _buildArabicContent(),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArabicContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(FurqanSpace.md),
      decoration: BoxDecoration(
        color: widget.isDark
            ? Colors.white.withValues(alpha: 0.05)
            : const Color(0xFFD97706).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(FurqanRadius.md),
        border: Border.all(
          color: widget.isDark
              ? Colors.white.withValues(alpha: 0.1)
              : const Color(0xFFD97706).withValues(alpha: 0.1),
        ),
      ),
      child: _buildHighlightedText(
        widget.hadith.arabic,
        TextStyle(
          fontFamily: 'Amiri',
          fontSize: 18,
          height: 1.8,
          color: widget.isDark ? Colors.white : Colors.black87,
        ),
        isRtl: true,
      ),
    );
  }

  Widget _buildEnglishContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: widget.isDark
            ? Colors.white.withValues(alpha: 0.03)
            : Colors.grey.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(FurqanRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.hadith.narratorEn != null &&
              widget.hadith.narratorEn!.isNotEmpty)
            Text(
              widget.hadith.narratorEn!,
              style: TextStyle(
                fontSize: FurqanType.minimum,
                fontStyle: FontStyle.italic,
                color: widget.isDark ? Colors.white60 : Colors.black54,
              ),
            ),
          if (widget.hadith.textEn != null &&
              widget.hadith.textEn!.isNotEmpty) ...[
            const SizedBox(height: FurqanSpace.xs),
            _buildHighlightedText(
              widget.hadith.textEn!,
              TextStyle(
                fontSize: FurqanType.label,
                height: 1.5,
                color: widget.isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
