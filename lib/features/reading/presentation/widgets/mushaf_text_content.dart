import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:async';
import 'dart:developer' as dev;
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import '../../domain/entities/mushaf_text_ayah.dart';
import '../../domain/entities/mushaf_text_surah.dart';
import '../cubit/mushaf_text_cubit.dart';
import '../cubit/mushaf_text_state.dart';
import 'verse_actions.dart';
import 'mushaf_surah_header.dart';

// --- WIDGETS ---

class MushafPageIndicator extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final bool isDark;
  final bool isLandscape;

  const MushafPageIndicator({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.isDark,
    required this.isLandscape,
  });

  @override
  Widget build(BuildContext context) {
    String text;
    if (isLandscape) {
      // Show "1-2 / 10" style
      final p1 = currentPage + 1;
      final p2 = p1 + 1;
      final p2Str = p2 > totalPages ? '' : '-$p2';
      text = '$p1$p2Str / $totalPages';
    } else {
      text = '${currentPage + 1} / $totalPages';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.1)
            : Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text.localizedDigits(context),
        textDirection: ui.TextDirection.ltr,
        style: TextStyle(
          fontSize: 14,
          color: isDark ? Colors.white70 : Colors.black54,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Completion button shown for single-page surahs
class MushafSinglePageCompletionButton extends StatelessWidget {
  final bool isDark;
  final VoidCallback onComplete;

  const MushafSinglePageCompletionButton({
    super.key,
    required this.isDark,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: onComplete,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [FurqanColors.emerald, FurqanColors.emeraldBright],
            ),
            borderRadius: BorderRadius.circular(FurqanRadius.xl),
            boxShadow: [
              BoxShadow(
                color: FurqanColors.emerald.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: FurqanSpace.sm),
              Text(
                'reading_completed'.tr(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MushafPageContent extends StatefulWidget {
  final MushafTextSurah surah;
  final List<MushafTextAyah> ayahs;
  final bool isDark;
  final double fontSize;
  final int pageNumber;
  final bool isFirstPage;
  final bool isLastPage;
  final MushafTextAyah? selectedAyah;
  final Function(MushafTextAyah) onAyahSelected;
  final bool Function(int surahNumber, int ayahNumber) isAyahBookmarked;
  final Future<void> Function(MushafTextAyah ayah) onToggleBookmark;
  final Future<void> Function(MushafTextAyah ayah) onListenAyah;
  final VoidCallback onCompleteSurah;

  const MushafPageContent({
    super.key,
    required this.surah,
    required this.ayahs,
    required this.isDark,
    required this.fontSize,
    required this.pageNumber,
    required this.isFirstPage,
    required this.isLastPage,
    required this.selectedAyah,
    required this.onAyahSelected,
    required this.isAyahBookmarked,
    required this.onToggleBookmark,
    required this.onListenAyah,
    required this.onCompleteSurah,
  });

  @override
  State<MushafPageContent> createState() => MushafPageContentState();
}

class MushafPageContentState extends State<MushafPageContent> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.isDark
            ? const Color(0xFF0F1420)
            : const Color(0xFFFAF8F3),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: widget.isDark
              ? FurqanColors.nightRaised
              : const Color(0xFFE8E4DB),
          width: 0.5,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              // If font size is default (24.0) or smaller, disable scrolling
              //physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  if (widget.isFirstPage) ...[
                    if (widget.surah.surahNumber != 9 &&
                        widget.surah.surahNumber != 1)
                      MushafBasmala(
                        isDark: widget.isDark,
                        fontSize: widget.fontSize,
                      ),
                    const SizedBox(height: FurqanSpace.md),
                  ],
                  MushafAyahSelectableText(
                    surah: widget.surah,
                    ayahs: widget.ayahs,
                    isDark: widget.isDark,
                    fontSize: widget.fontSize,
                    selectedAyah: widget.selectedAyah,
                    onAyahSelected: widget.onAyahSelected,
                    isAyahBookmarked: widget.isAyahBookmarked,
                    onToggleBookmark: widget.onToggleBookmark,
                    onListenAyah: widget.onListenAyah,
                    scrollController: _scrollController,
                  ),
                  if (widget.isLastPage) ...[
                    const SizedBox(height: FurqanSpace.xxl),
                    MushafSinglePageCompletionButton(
                      isDark: widget.isDark,
                      onComplete: widget.onCompleteSurah,
                    ),
                    const SizedBox(height: FurqanSpace.lg),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MushafAyahSelectableText extends StatefulWidget {
  final MushafTextSurah surah;
  final List<MushafTextAyah>? ayahs;
  final bool isDark;
  final double fontSize;
  final MushafTextAyah? selectedAyah;
  final Function(MushafTextAyah) onAyahSelected;
  final bool Function(int surahNumber, int ayahNumber) isAyahBookmarked;
  final Future<void> Function(MushafTextAyah ayah) onToggleBookmark;
  final Future<void> Function(MushafTextAyah ayah) onListenAyah;
  final ScrollController scrollController;

  const MushafAyahSelectableText({
    super.key,
    required this.surah,
    this.ayahs,
    required this.isDark,
    required this.fontSize,
    required this.selectedAyah,
    required this.onAyahSelected,
    required this.isAyahBookmarked,
    required this.onToggleBookmark,
    required this.onListenAyah,
    required this.scrollController,
  });

  List<MushafTextAyah> get displayAyahs => ayahs ?? surah.ayahs;

  @override
  State<MushafAyahSelectableText> createState() =>
      MushafAyahSelectableTextState();
}

class MushafAyahSelectableTextState extends State<MushafAyahSelectableText> {
  int? _temporaryHighlightAyah;
  Timer? _highlightTimer;
  final _taps = <(int, int), TapGestureRecognizer>{};
  bool _isAudioHighlight = false; // Track if highlight is from audio playback

  @override
  void initState() {
    super.initState();
    _checkHighlight();
  }

  @override
  void didUpdateWidget(covariant MushafAyahSelectableText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedAyah != oldWidget.selectedAyah) {
      _checkHighlight();
    }
  }

  void _checkHighlight() {
    final cubit = context.read<MushafTextCubit>();
    final highlightNum = cubit.state.highlightedAyahNumber;

    if (highlightNum != null) {
      setState(() {
        _temporaryHighlightAyah = highlightNum;
      });

      // Auto-scroll to the highlighted ayah
      _scrollToHighlightedAyah(highlightNum);

      // Only auto-clear if not from audio playback (audio clears on completion)
      if (!_isAudioHighlight) {
        _highlightTimer?.cancel();
        _highlightTimer = Timer(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _temporaryHighlightAyah = null;
            });
            cubit.clearHighlight();
          }
        });
      }
    } else {
      // Highlight was cleared externally (audio finished)
      setState(() {
        _temporaryHighlightAyah = null;
        _isAudioHighlight = false;
      });
    }
  }

  /// Scrolls to make the highlighted ayah visible
  void _scrollToHighlightedAyah(int ayahNumber) {
    // Find the index of the ayah in the current page
    final ayahIndex = widget.displayAyahs.indexWhere(
      (ayah) => ayah.ayahNumber == ayahNumber,
    );

    if (ayahIndex == -1) {
      // Ayah not on this page
      return;
    }

    // Wait for the widget to build, then scroll
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.scrollController.hasClients) return;

      // Estimate scroll position based on ayah index
      // Each ayah takes approximately (fontSize * 2.0 line height) * estimated lines
      const estimatedLinesPerAyah = 2.5; // Average lines per ayah
      final lineHeight = widget.fontSize * 2.0; // From TextStyle height: 2.0
      final estimatedOffset = ayahIndex * estimatedLinesPerAyah * lineHeight;

      // Get the scroll controller's max scroll extent
      final maxScroll = widget.scrollController.position.maxScrollExtent;
      final viewportHeight = widget.scrollController.position.viewportDimension;

      // Calculate target offset (scroll to center the ayah if possible)
      final targetOffset = (estimatedOffset - viewportHeight / 3).clamp(
        0.0,
        maxScroll,
      );

      // Animate to the target position
      widget.scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );

      dev.log(
        '🕌 Auto-scrolled to ayah $ayahNumber at estimated offset $targetOffset',
      );
    });
  }

  /// Set highlight from audio playback (won't auto-clear)
  void setAudioHighlight(int ayahNumber) {
    _highlightTimer?.cancel();
    setState(() {
      _temporaryHighlightAyah = ayahNumber;
      _isAudioHighlight = true;
    });
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    for (final recognizer in _taps.values) {
      recognizer.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MushafTextCubit, MushafTextState>(
      listenWhen: (prev, curr) =>
          prev.highlightedAyahNumber != curr.highlightedAyahNumber,
      listener: (context, state) {
        _checkHighlight();
      },
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final textSpans = <InlineSpan>[];

    final visible = widget.displayAyahs
        .map((a) => (a.surahNumber, a.ayahNumber))
        .toSet();
    _taps.removeWhere((index, tap) {
      if (visible.contains(index)) return false;
      tap.dispose();
      return true;
    });
    for (final ayah in widget.displayAyahs) {
      final tap =
          _taps.putIfAbsent((
              ayah.surahNumber,
              ayah.ayahNumber,
            ), TapGestureRecognizer.new)
            ..onTap = () {
              widget.onAyahSelected(ayah);
              _showAyahActionsSheet(ayah);
            };
      textSpans.add(
        TextSpan(
          text: ayah.arabicText,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: widget.fontSize,
            height: 2.0,
            color: widget.isDark ? Colors.white : Colors.black87,
            backgroundColor: widget.selectedAyah?.ayahNumber == ayah.ayahNumber
                ? FurqanColors.emerald.withValues(alpha: 0.2)
                : (_temporaryHighlightAyah == ayah.ayahNumber
                      ? FurqanColors.emeraldBright.withValues(alpha: 0.4)
                      : null),
          ),
          recognizer: tap,
        ),
      );

      textSpans.add(
        TextSpan(
          text: ' ${ayah.ayahSeparator} ',
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: widget.fontSize * 0.85,
            color: widget.isDark
                ? FurqanColors.gold
                : FurqanColors.emerald,
            fontWeight: FontWeight.w600,
          ),
          recognizer: tap,
        ),
      );
    }

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: RichText(
        text: TextSpan(children: textSpans),
        textDirection: ui.TextDirection.rtl,
        textAlign: TextAlign.justify,
      ),
    );
  }

  void _showAyahActionsSheet(MushafTextAyah ayah) {
    VerseActions(context, ayah: ayah).show(
      ayah.surahNumber,
      ayah.ayahNumber,
      bookmarked: widget.isAyahBookmarked(ayah.surahNumber, ayah.ayahNumber),
      onBookmark: () => widget.onToggleBookmark(ayah),
      onListen: () => widget.onListenAyah(ayah),
    );
  }
}
