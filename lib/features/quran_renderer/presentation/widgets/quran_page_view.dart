import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/basmala_widget.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/surah_header_widget.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/verse_frame_widget.dart';

/// Callback for verse taps / long-presses.
typedef OnVerseTap = void Function(int surahNumber, int verseNumber);

/// Custom Quran page renderer that produces a Mushaf-like layout.
///
/// For each Mushaf page it:
///   1. Renders surah headers when a new surah begins on the page.
///   2. Renders a centred Basmala for applicable surahs.
///   3. Lays out verse text in a flowing [RichText] block with inline
///      end-of-ayah markers (﴿١٢٣﴾), giving a natural Mushaf look.
///   4. Scales the font dynamically to fill the available space.
///
/// This is a *Stateful* widget so that [GestureRecognizer]s on [TextSpan]s
/// are properly disposed when the page leaves the viewport.
class QuranPageView extends StatefulWidget {
  final int pageNumber;
  final bool isDark;

  /// Surah + ayah to highlight (e.g. search result, audio playback).
  final int? highlightSurah;
  final int? highlightAyah;

  /// Called on long-press of a verse region.
  final OnVerseTap? onVerseLongPress;

  const QuranPageView({
    super.key,
    required this.pageNumber,
    this.isDark = false,
    this.highlightSurah,
    this.highlightAyah,
    this.onVerseLongPress,
  });

  @override
  State<QuranPageView> createState() => _QuranPageViewState();
}

class _QuranPageViewState extends State<QuranPageView> {
  final List<GestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(QuranPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber ||
        oldWidget.highlightSurah != widget.highlightSurah ||
        oldWidget.highlightAyah != widget.highlightAyah) {
      // Dispose old recognizers and rebuild.
      for (final r in _recognizers) {
        r.dispose();
      }
      _recognizers.clear();
    }
  }

  LongPressGestureRecognizer _createRecognizer(int surah, int ayah) {
    final r = LongPressGestureRecognizer()
      ..onLongPress = () => widget.onVerseLongPress?.call(surah, ayah);
    _recognizers.add(r);
    return r;
  }

  @override
  Widget build(BuildContext context) {
    // Clear old recognizers on every build so they are recreated fresh.
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();

    final isDark = widget.isDark;
    final bgColor = isDark
        ? const Color(0xFF1A1A2E)
        : const Color(0xFFFEF8E2);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return Container(
      color: bgColor,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final maxHeight = constraints.maxHeight;

          // Dynamic font size based on screen width.
          final baseFontSize = (maxWidth * 0.052).clamp(16.0, 32.0);

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: maxWidth * 0.04,
                vertical: maxHeight * 0.01,
              ),
              child: _buildPageContent(
                context,
                textColor: textColor,
                fontSize: baseFontSize,
                maxWidth: maxWidth * 0.92,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPageContent(
    BuildContext context, {
    required Color textColor,
    required double fontSize,
    required double maxWidth,
  }) {
    final ranges = getPageData(widget.pageNumber);
    if (ranges.isEmpty) {
      return const Center(child: Text('No data for this page'));
    }

    final List<Widget> children = [];
    final List<InlineSpan> currentSpans = [];
    int? currentFlowSurah;

    // Iterate through each surah range on this page.
    for (final range in ranges) {
      final surahNum = range['surah'] as int;
      final startAyah = range['start'] as int;
      final endAyah = range['end'] as int;

      // Check if a new surah starts on this page.
      final surahStarts = startAyah == 1;

      if (surahStarts) {
        // Flush any accumulated text from the previous surah.
        if (currentSpans.isNotEmpty) {
          children.add(_buildTextBlock(currentSpans, textColor, fontSize));
          currentSpans.clear();
        }

        // ── Surah Header ──
        final juzNum = getJuzNumber(surahNum, 1);
        final hizbNum = getHizbNumber(widget.pageNumber);
        children.add(
          SurahHeaderWidget(
            surahNumber: surahNum,
            juzNumber: juzNum,
            hizbNumber: hizbNum,
            isDark: isDark,
            maxWidth: maxWidth,
          ),
        );

        // ── Basmala ──
        if (surahHasBasmala(surahNum)) {
          children.add(BasmalaWidget(isDark: isDark, fontSize: fontSize));
        }

        currentFlowSurah = surahNum;
      } else if (currentFlowSurah != surahNum) {
        // Continuation from previous page — no header needed.
        currentFlowSurah = surahNum;
      }

      // ── Verse text with inline markers ──
      for (int ayah = startAyah; ayah <= endAyah; ayah++) {
        String text;
        try {
          text = getVerse(surahNum, ayah);
        } catch (_) {
          continue;
        }

        final isHighlighted =
            widget.highlightSurah == surahNum && widget.highlightAyah == ayah;

        // Verse text span
        currentSpans.add(
          TextSpan(
            text: text,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: fontSize,
              color: textColor,
              height: 1.85,
              backgroundColor: isHighlighted
                  ? const Color(0xFF10B981).withValues(alpha: 0.25)
                  : null,
            ),
            recognizer: widget.onVerseLongPress != null
                ? _createRecognizer(surahNum, ayah)
                : null,
          ),
        );

        // End-of-ayah marker
        currentSpans.add(
          buildVerseMarkerSpan(
            verseNumber: ayah,
            color: isDark
                ? const Color(0xFF10B981)
                : const Color(0xFF065F46),
            fontSize: fontSize,
          ),
        );
      }
    }

    // Flush remaining spans.
    if (currentSpans.isNotEmpty) {
      children.add(_buildTextBlock(currentSpans, textColor, fontSize));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ],
    );
  }

  /// Wraps a list of [InlineSpan]s in a [RichText] with proper RTL and
  /// justified alignment for a natural Mushaf appearance.
  Widget _buildTextBlock(
    List<InlineSpan> spans,
    Color textColor,
    double fontSize,
  ) {
    return Text.rich(
      TextSpan(children: List<InlineSpan>.from(spans)),
      textAlign: TextAlign.justify,
      textDirection: TextDirection.rtl,
      style: TextStyle(
        fontFamily: 'Amiri',
        fontSize: fontSize,
        color: textColor,
        height: 1.85,
      ),
    );
  }
}

/// Cached wrapper that uses [AutomaticKeepAliveClientMixin] + [RepaintBoundary]
/// to prevent unnecessary rebuilds in a [PageView].
class CachedQuranPage extends StatefulWidget {
  final Widget child;

  const CachedQuranPage({super.key, required this.child});

  @override
  State<CachedQuranPage> createState() => _CachedQuranPageState();
}

class _CachedQuranPageState extends State<CachedQuranPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RepaintBoundary(child: widget.child);
  }
}
