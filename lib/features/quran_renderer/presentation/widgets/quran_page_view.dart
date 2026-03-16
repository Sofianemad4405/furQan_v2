import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:furqan/features/quran_renderer/data/mushaf_page_themes.dart';
import 'package:furqan/features/quran_renderer/data/qcf_font_loader.dart';
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';

/// Callback for verse long-press.
typedef OnVerseTap = void Function(int surahNumber, int verseNumber);

/// Standard Mushaf lines per page (pages 3–603).
const int _kStandardLineCount = 15;

/// QCF Mushaf page renderer using per-page Uthmanic fonts.
///
/// Layout strategy:
///   1. Build an ordered list of page *elements* (surah headers, basmalas,
///      verse-text segments).
///   2. For each verse-text segment, concatenate all `qcfData` words and use
///      [TextPainter] binary-search to compute natural line breaks at a
///      dynamically determined font size.
///   3. Render each computed text line inside a [FittedBox] so it stretches
///      to fill the full page width — giving perfect Mushaf-style
///      justification on every device.
///   4. A [LayoutBuilder] provides the exact available height; lines and
///      headers are distributed evenly across that height.
class QuranPageView extends StatefulWidget {
  final int pageNumber;

  /// Theme index (0–16) from [mushafBackgroundColors] etc.
  final int themeIndex;

  /// Surah + ayah to highlight (e.g. search result, audio playback).
  final int? highlightSurah;
  final int? highlightAyah;

  /// Called on long-press of a verse region.
  final OnVerseTap? onVerseLongPress;

  /// Bookmarked ayahs shown with a gold tint.  Key format: `'surah:ayah'`.
  final Set<String>? bookmarkedAyahs;

  const QuranPageView({
    super.key,
    required this.pageNumber,
    this.themeIndex = 0,
    this.highlightSurah,
    this.highlightAyah,
    this.onVerseLongPress,
    this.bookmarkedAyahs,
  });

  @override
  State<QuranPageView> createState() => _QuranPageViewState();
}

// ---------------------------------------------------------------------------
// Element types produced by the page builder
// ---------------------------------------------------------------------------

enum _ElementType { header, basmala, verseLine }

class _PageElement {
  final _ElementType type;
  final int surahNumber;
  final String text;
  final List<_VerseSpan> spans;

  const _PageElement({
    required this.type,
    this.surahNumber = 0,
    this.text = '',
    this.spans = const [],
  });
}

/// One verse (or partial verse) region within a text line.
class _VerseSpan {
  final int surah;
  final int ayah;
  final int start;
  final int end;
  const _VerseSpan(this.surah, this.ayah, this.start, this.end);
}

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

class _QuranPageViewState extends State<QuranPageView> {
  // Static layout cache: avoids repeating the expensive TextPainter / binary-
  // search computation for pages that have already been rendered.
  // Key = '$pageNumber:$fontFamily:${availableWidth.round()}'
  static final Map<String, List<_PageElement>> _layoutCache = {};

  String? _fontFamily;
  bool _fontError = false;
  String _selectedSpan = '';

  @override
  void initState() {
    super.initState();
    _loadFont();
  }

  @override
  void didUpdateWidget(QuranPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber) {
      _selectedSpan = '';
      _loadFont();
    }
  }

  Future<void> _loadFont() async {
    final cached = QcfFontLoader.instance.getFontFamilySync(widget.pageNumber);
    if (cached != null) {
      if (mounted) setState(() => _fontFamily = cached);
      QcfFontLoader.instance.preloadRange(widget.pageNumber);
      return;
    }
    setState(() {
      _fontFamily = null;
      _fontError = false;
    });
    try {
      final family = await QcfFontLoader.instance.loadPageFont(
        widget.pageNumber,
      );
      if (mounted) setState(() => _fontFamily = family);
      QcfFontLoader.instance.preloadRange(widget.pageNumber);
    } catch (_) {
      if (mounted) setState(() => _fontError = true);
    }
  }

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final idx = clampThemeIndex(widget.themeIndex);
    final bgColor = mushafBackgroundColors[idx];
    final isEvenPage = widget.pageNumber.isEven;

    // Show blank background while the font loads (no spinner).
    if (_fontFamily == null) {
      return Container(
        decoration: BoxDecoration(
          color: bgColor,
          boxShadow: [
            if (isEvenPage)
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.2),
                spreadRadius: 2,
                blurRadius: 6,
                offset: const Offset(-3, 0),
              ),
          ],
        ),
        child: _fontError
            ? Center(
                child: Text(
                  'تعذّر تحميل الخط',
                  style: TextStyle(
                    color: mushafPrimaryColors[idx].withValues(alpha: 0.5),
                  ),
                ),
              )
            : const SizedBox.expand(),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        boxShadow: [
          if (isEvenPage)
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.2),
              spreadRadius: 2,
              blurRadius: 6,
              offset: const Offset(-3, 0),
            ),
        ],
      ),
      child: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: LayoutBuilder(
            builder: (context, constraints) => _buildPage(context, constraints),
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Page layout
  // -------------------------------------------------------------------------

  Widget _buildPage(BuildContext context, BoxConstraints constraints) {
    final idx = clampThemeIndex(widget.themeIndex);
    final pageNumber = widget.pageNumber;
    final availableWidth = constraints.maxWidth * 0.94;
    final horizontalPad = constraints.maxWidth * 0.03;
    // Small safety margin so Arabic diacritics on the last row are not clipped.
    final availableHeight = constraints.maxHeight - 8;
    final textColor = mushafPrimaryColors[idx];
    final highlightColor = mushafHighlightColors[idx];

    final ranges = getPageData(pageNumber);
    if (ranges.isEmpty) {
      return Center(
        child: Text(
          'لا توجد بيانات',
          style: TextStyle(color: textColor.withValues(alpha: 0.5)),
        ),
      );
    }

    // ── Special pages: centered, natural-height render (no 15-line grid) ──
    if (pageNumber == 1) return _buildPage1Decorative(constraints, idx);
    if (pageNumber == 2) return _buildPage2(constraints, idx);

    // ── Layout cache ──
    final cacheKey = '$pageNumber:$_fontFamily:${availableWidth.round()}';
    final cachedElements = _layoutCache[cacheKey];
    if (cachedElements != null) {
      final lineSlotHeight =
          availableHeight / cachedElements.length.clamp(1, 100);
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPad),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final el in cachedElements)
              SizedBox(
                width: availableWidth,
                height: lineSlotHeight,
                child: _buildElement(
                  el,
                  availableWidth,
                  lineSlotHeight,
                  textColor,
                  highlightColor,
                  idx,
                ),
              ),
          ],
        ),
      );
    }

    // ── 1. Build ordered element placeholders & verse segments ──
    final elementPlaceholders = <_PageElement>[];
    final segmentInsertionIndices = <int>[];
    final segments = <List<_VerseWord>>[];
    List<_VerseWord> currentSegment = [];
    int headerCount = 0;
    int basmalaCount = 0;

    for (final range in ranges) {
      final surahNum = range['surah'] as int;
      final startAyah = range['start'] as int;
      final endAyah = range['end'] as int;

      for (int ayah = startAyah; ayah <= endAyah; ayah++) {
        if (ayah == 1) {
          if (currentSegment.isNotEmpty) {
            segments.add(currentSegment);
            segmentInsertionIndices.add(elementPlaceholders.length - 1);
            currentSegment = [];
          }

          elementPlaceholders.add(
            _PageElement(type: _ElementType.header, surahNumber: surahNum),
          );
          headerCount++;

          if (surahHasBasmala(surahNum) && pageNumber != 1) {
            elementPlaceholders.add(
              const _PageElement(type: _ElementType.basmala),
            );
            basmalaCount++;
          }
        }

        String verseText;
        try {
          verseText = getVerseQcfData(surahNum, ayah);
        } catch (_) {
          continue;
        }
        for (final w in verseText.split(' ').where((w) => w.isNotEmpty)) {
          currentSegment.add(_VerseWord(surahNum, ayah, w));
        }
      }
    }
    if (currentSegment.isNotEmpty) {
      segments.add(currentSegment);
      segmentInsertionIndices.add(elementPlaceholders.length - 1);
    }

    // ── 2. Target line count ──
    const int targetTotalRows = _kStandardLineCount;
    final verseLineCount = (targetTotalRows - headerCount - basmalaCount).clamp(
      1,
      100,
    );

    final totalWords = segments.fold<int>(0, (s, seg) => s + seg.length);
    final segLines = <int>[];
    int assigned = 0;
    for (int i = 0; i < segments.length; i++) {
      if (i == segments.length - 1) {
        segLines.add((verseLineCount - assigned).clamp(1, 100));
      } else {
        final share = totalWords > 0
            ? (segments[i].length / totalWords * verseLineCount).round().clamp(
                1,
                verseLineCount - assigned - (segments.length - i - 1),
              )
            : 1;
        segLines.add(share);
        assigned += share;
      }
    }

    // ── 3. Compute line breaks per segment ──
    final segmentLines = <List<_PageElement>>[];
    for (int i = 0; i < segments.length; i++) {
      segmentLines.add(
        _computeSegmentLines(segments[i], segLines[i], availableWidth),
      );
    }

    // ── 4. Merge into final element list ──
    final finalElements = <_PageElement>[];

    int nextSeg = 0;
    if (segments.isNotEmpty && segmentInsertionIndices.isNotEmpty) {
      if (segmentInsertionIndices[0] < 0 || elementPlaceholders.isEmpty) {
        finalElements.addAll(segmentLines[0]);
        nextSeg = 1;
      }
    }
    for (int i = 0; i < elementPlaceholders.length; i++) {
      finalElements.add(elementPlaceholders[i]);
      while (nextSeg < segmentInsertionIndices.length &&
          segmentInsertionIndices[nextSeg] == i) {
        finalElements.addAll(segmentLines[nextSeg]);
        nextSeg++;
      }
    }
    while (nextSeg < segmentLines.length) {
      finalElements.addAll(segmentLines[nextSeg]);
      nextSeg++;
    }

    if (finalElements.isEmpty) return const SizedBox.shrink();

    final lineSlotHeight = availableHeight / finalElements.length.clamp(1, 100);

    // Hair-space after the first glyph of the first verse line to prevent
    // QCF glyph-0 and glyph-1 from visually overlapping.
    final firstVLIdx = finalElements.indexWhere(
      (el) => el.type == _ElementType.verseLine,
    );
    if (firstVLIdx >= 0 && finalElements[firstVLIdx].text.length > 1) {
      final el = finalElements[firstVLIdx];
      final newText = '${el.text[0]}\u200A${el.text.substring(1)}';
      int shift(int p) => p > 0 ? p + 1 : p;
      finalElements[firstVLIdx] = _PageElement(
        type: el.type,
        text: newText,
        spans: el.spans
            .map(
              (s) => _VerseSpan(s.surah, s.ayah, shift(s.start), shift(s.end)),
            )
            .toList(),
      );
    }

    _layoutCache[cacheKey] = List.of(finalElements);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPad),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final el in finalElements)
            SizedBox(
              width: availableWidth,
              height: lineSlotHeight,
              child: _buildElement(
                el,
                availableWidth,
                lineSlotHeight,
                textColor,
                highlightColor,
                idx,
              ),
            ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Compute line breaks for a verse-text segment
  // -------------------------------------------------------------------------

  List<_PageElement> _computeSegmentLines(
    List<_VerseWord> words,
    int targetLines,
    double maxWidth,
  ) {
    if (words.isEmpty || targetLines <= 0) return [];

    const wordSep = '\u2009\u200B'; // thin space + zero-width space
    final buf = StringBuffer();
    final wordRanges = <_WordRange>[];
    for (int i = 0; i < words.length; i++) {
      final start = buf.length;
      buf.write(words[i].text);
      wordRanges.add(_WordRange(words[i], start, buf.length));
      if (i < words.length - 1) buf.write(wordSep);
    }
    final fullText = buf.toString();

    // Binary-search for the fontSize that gives exactly targetLines.
    double lo = 5.0, hi = 80.0;
    double bestSize = 28.0;
    for (int iter = 0; iter < 20; iter++) {
      final mid = (lo + hi) / 2;
      final n = _measureLineCount(fullText, mid, maxWidth);
      if (n <= targetLines) {
        bestSize = mid;
        lo = mid;
      } else {
        hi = mid;
      }
    }

    // Get line boundaries at bestSize.
    final tp = TextPainter(
      text: TextSpan(
        text: fullText,
        style: TextStyle(
          fontFamily: _fontFamily,
          fontSize: bestSize,
          letterSpacing: 0,
          wordSpacing: 0,
          height: 1.4,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout(maxWidth: maxWidth);

    final metrics = tp.computeLineMetrics();
    final result = <_PageElement>[];
    int prevEnd = 0;

    for (int i = 0; i < metrics.length; i++) {
      final yCenter =
          metrics[i].baseline - metrics[i].ascent + metrics[i].height / 2;
      final pos = tp.getPositionForOffset(Offset(maxWidth / 2, yCenter));
      final range = tp.getLineBoundary(pos);

      final lineStart = range.start.clamp(prevEnd, fullText.length);
      final lineEnd = range.end.clamp(lineStart, fullText.length);
      prevEnd = lineEnd;

      var lineText = fullText.substring(lineStart, lineEnd);
      lineText = lineText.replaceAll('\u200B', '').replaceAll('\u2009', '');
      if (lineText.isEmpty) continue;

      final spans = <_VerseSpan>[];
      int localCursor = 0;
      for (final wr in wordRanges) {
        if (wr.end <= lineStart || wr.start >= lineEnd) continue;
        final idx = lineText.indexOf(wr.word.text, localCursor);
        if (idx < 0) continue;
        final prev = spans.isNotEmpty ? spans.last : null;
        if (prev != null &&
            prev.surah == wr.word.surah &&
            prev.ayah == wr.word.ayah) {
          spans[spans.length - 1] = _VerseSpan(
            wr.word.surah,
            wr.word.ayah,
            prev.start,
            idx + wr.word.text.length,
          );
        } else {
          spans.add(
            _VerseSpan(
              wr.word.surah,
              wr.word.ayah,
              idx,
              idx + wr.word.text.length,
            ),
          );
        }
        localCursor = idx + wr.word.text.length;
      }

      result.add(
        _PageElement(
          type: _ElementType.verseLine,
          text: lineText,
          spans: spans,
        ),
      );
    }

    tp.dispose();
    return result;
  }

  int _measureLineCount(String text, double fontSize, double maxWidth) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: _fontFamily,
          fontSize: fontSize,
          letterSpacing: 0,
          wordSpacing: 0,
          height: 1.4,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout(maxWidth: maxWidth);
    final count = tp.computeLineMetrics().length;
    tp.dispose();
    return count;
  }

  // -------------------------------------------------------------------------
  // Element renderers
  // -------------------------------------------------------------------------

  Widget _buildElement(
    _PageElement el,
    double width,
    double slotHeight,
    Color textColor,
    Color highlightColor,
    int idx,
  ) {
    switch (el.type) {
      case _ElementType.header:
        return _buildSurahHeader(el.surahNumber, width, slotHeight, idx);
      case _ElementType.basmala:
        return _buildBasmalaLine(width, textColor);
      case _ElementType.verseLine:
        return _buildVerseLine(el, width, textColor, highlightColor);
    }
  }

  // -------------------------------------------------------------------------
  // Surah Header — traditional Mushaf ornamental banner
  // -------------------------------------------------------------------------

  Widget _buildSurahHeader(
    int surahNumber,
    double width,
    double slotHeight,
    int themeIdx,
  ) {
    final primaryColor = mushafPrimaryColors[themeIdx];
    final secondaryColor = mushafSecondaryColors[themeIdx];
    final bgColor = mushafBackgroundColors[themeIdx];
    final isDark = isMushafThemeDark(themeIdx);
    final surahName = getSurahNameArabic(surahNumber);
    final verseCount = getVerseCount(surahNumber);
    final quranFontFamily = _fontFamily ?? 'UthmanicHafs1';

    return SizedBox(
      width: width,
      height: slotHeight,
      child: CustomPaint(
        painter: _SurahHeaderPainter(
          primaryColor: primaryColor,
          secondaryColor: secondaryColor,
          bgColor: bgColor,
          isDark: isDark,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 52,
                  child: Text(
                    'آياتها\n${_toArabicNumerals(verseCount)}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: slotHeight * 0.24,
                      color: primaryColor,
                      height: 1.35,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: secondaryColor.withValues(
                        alpha: isDark ? 0.16 : 0.10,
                      ),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: secondaryColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'سُورَةُ $surahName',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: quranFontFamily,
                          fontSize: slotHeight * 0.46,
                          fontWeight: FontWeight.w700,
                          color: primaryColor,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 52,
                  child: Text(
                    'ترتيبها\n${_toArabicNumerals(surahNumber)}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: slotHeight * 0.24,
                      color: primaryColor,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Basmala line — UthmanicHafs1 font (Unicode Arabic)
  // -------------------------------------------------------------------------

  Widget _buildBasmalaLine(double width, Color textColor) {
    final basmalaText = getVerse(1, 1);
    final quranFontFamily = _fontFamily ?? 'UthmanicHafs1';

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        basmalaText,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: quranFontFamily,
          fontSize: 22,
          color: textColor,
          fontWeight: FontWeight.w600,
          height: 2.0,
          letterSpacing: 0,
          wordSpacing: 0,
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Verse-text line — stretched to full width via FittedBox
  // -------------------------------------------------------------------------

  Widget _buildVerseLine(
    _PageElement el,
    double width,
    Color textColor,
    Color highlightColor,
  ) {
    final children = <InlineSpan>[];
    int cursor = 0;

    for (final vs in el.spans) {
      if (vs.start > cursor) {
        children.add(
          TextSpan(
            text: el.text.substring(cursor, vs.start),
            style: TextStyle(
              fontFamily: _fontFamily,
              color: textColor,
              letterSpacing: 0,
              wordSpacing: 0,
            ),
          ),
        );
      }

      final spanKey = '${vs.surah}:${vs.ayah}';
      final isHighlighted =
          widget.highlightSurah == vs.surah && widget.highlightAyah == vs.ayah;
      final isPressed = _selectedSpan == spanKey;
      final isBookmarked = widget.bookmarkedAyahs?.contains(spanKey) ?? false;

      children.add(
        TextSpan(
          text: el.text.substring(vs.start, vs.end),
          recognizer: LongPressGestureRecognizer()
            ..onLongPress = () {
              HapticFeedback.mediumImpact();
              setState(() => _selectedSpan = spanKey);
              widget.onVerseLongPress?.call(vs.surah, vs.ayah);
            }
            ..onLongPressUp = () {
              setState(() => _selectedSpan = '');
            }
            ..onLongPressCancel = () {
              setState(() => _selectedSpan = '');
            },
          style: TextStyle(
            fontFamily: _fontFamily,
            color: textColor,
            letterSpacing: 0,
            wordSpacing: 0,
            backgroundColor: (isHighlighted || isPressed)
                ? highlightColor.withValues(alpha: 0.25)
                : isBookmarked
                ? const Color(0xFFF59E0B).withValues(alpha: 0.20)
                : Colors.transparent,
          ),
        ),
      );
      cursor = vs.end;
    }

    if (cursor < el.text.length) {
      children.add(
        TextSpan(
          text: el.text.substring(cursor),
          style: TextStyle(
            fontFamily: _fontFamily,
            color: textColor,
            letterSpacing: 0,
            wordSpacing: 0,
          ),
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.fitWidth,
      alignment: AlignmentDirectional.center,
      child: RichText(
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        text: TextSpan(children: children),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Pages 1 & 2 — centered text block
  // -------------------------------------------------------------------------

  Widget _buildPage1Decorative(BoxConstraints constraints, int themeIdx) =>
      _buildSpecialPage(constraints, themeIdx, pageNumber: 1);

  Widget _buildPage2(BoxConstraints constraints, int themeIdx) =>
      _buildSpecialPage(constraints, themeIdx, pageNumber: 2);

  Widget _buildSpecialPage(
    BoxConstraints constraints,
    int themeIdx, {
    required int pageNumber,
  }) {
    final textColor = mushafPrimaryColors[themeIdx];
    final highlightColor = mushafHighlightColors[themeIdx];
    final hPad = constraints.maxWidth * 0.06;
    final width = constraints.maxWidth * 0.88;

    final ranges = getPageData(pageNumber);
    final surahNum = ranges.first['surah'] as int;

    final verseSpans = <InlineSpan>[];

    if (pageNumber == 2) {
      final basmalaText = getVerse(1, 1);
      verseSpans.add(
        TextSpan(
          text: '$basmalaText\n',
          style: TextStyle(
            fontFamily: _fontFamily ?? 'UthmanicHafs1',
            fontSize: 22,
            color: textColor,
            fontWeight: FontWeight.w600,
            height: 2.2,
            letterSpacing: 0,
            wordSpacing: 0,
          ),
        ),
      );
    }

    for (final range in ranges) {
      final s = range['surah'] as int;
      final start = range['start'] as int;
      final end = range['end'] as int;

      for (int ayah = start; ayah <= end; ayah++) {
        String verseText;
        try {
          verseText = getVerseQcfData(s, ayah);
        } catch (_) {
          continue;
        }

        final spanKey = '$s:$ayah';
        final isHighlighted =
            widget.highlightSurah == s && widget.highlightAyah == ayah;
        final isBookmarked = widget.bookmarkedAyahs?.contains(spanKey) ?? false;

        verseSpans.add(
          TextSpan(
            text: (ayah == start && ayah == ranges.first['start'])
                ? '${verseText.substring(0, 1)}\u200A${verseText.substring(1)}'
                : verseText,
            recognizer: LongPressGestureRecognizer()
              ..onLongPress = () {
                HapticFeedback.mediumImpact();
                setState(() => _selectedSpan = spanKey);
                widget.onVerseLongPress?.call(s, ayah);
              }
              ..onLongPressUp = () {
                setState(() => _selectedSpan = '');
              }
              ..onLongPressCancel = () {
                setState(() => _selectedSpan = '');
              },
            style: TextStyle(
              fontFamily: _fontFamily,
              color: textColor,
              letterSpacing: 0,
              wordSpacing: 0,
              backgroundColor: (isHighlighted || _selectedSpan == spanKey)
                  ? highlightColor.withValues(alpha: 0.25)
                  : isBookmarked
                  ? const Color(0xFFF59E0B).withValues(alpha: 0.20)
                  : Colors.transparent,
            ),
          ),
        );
      }
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          child: SizedBox(
            width: width,
            height: 54,
            child: _buildSurahHeader(surahNum, width, 54, themeIdx),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: width,
                child: RichText(
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  locale: const Locale('ar'),
                  text: TextSpan(
                    style: TextStyle(
                      fontFamily: _fontFamily,
                      fontSize: 28,
                      color: textColor,
                      height: 2.2,
                      letterSpacing: 0,
                      wordSpacing: 0,
                    ),
                    children: verseSpans,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

class _VerseWord {
  final int surah;
  final int ayah;
  final String text;
  const _VerseWord(this.surah, this.ayah, this.text);
}

class _WordRange {
  final _VerseWord word;
  final int start;
  final int end;
  const _WordRange(this.word, this.start, this.end);
}

/// Eastern Arabic-Indic numeral conversion.
String _toArabicNumerals(int n) {
  const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return n.toString().split('').map((c) {
    final d = int.tryParse(c);
    return d != null ? eastern[d] : c;
  }).join();
}

// ---------------------------------------------------------------------------
// Surah Header CustomPainter — traditional Mushaf ornamental frame
// ---------------------------------------------------------------------------

class _SurahHeaderPainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;
  final Color bgColor;
  final bool isDark;

  _SurahHeaderPainter({
    required this.primaryColor,
    required this.secondaryColor,
    required this.bgColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = h * 0.18;

    final outerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(r),
    );
    canvas.drawRRect(
      outerRect,
      Paint()
        ..color = secondaryColor.withValues(alpha: isDark ? 0.35 : 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    const inset = 3.5;
    final innerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(inset, inset, w - inset * 2, h - inset * 2),
      Radius.circular(r * 0.7),
    );
    canvas.drawRRect(
      innerRect,
      Paint()
        ..color = secondaryColor.withValues(alpha: isDark ? 0.22 : 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final fillRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        inset + 0.5,
        inset + 0.5,
        w - inset * 2 - 1,
        h - inset * 2 - 1,
      ),
      Radius.circular(r * 0.6),
    );
    canvas.drawRRect(
      fillRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            secondaryColor.withValues(alpha: isDark ? 0.06 : 0.08),
            secondaryColor.withValues(alpha: isDark ? 0.12 : 0.16),
            secondaryColor.withValues(alpha: isDark ? 0.06 : 0.08),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    _drawMedallion(
      canvas,
      Offset(r + 4, h / 2),
      h * 0.22,
      secondaryColor,
      isDark,
    );
    _drawMedallion(
      canvas,
      Offset(w - r - 4, h / 2),
      h * 0.22,
      secondaryColor,
      isDark,
    );

    final accent = Paint()
      ..color = secondaryColor.withValues(alpha: isDark ? 0.15 : 0.2)
      ..strokeWidth = 0.5;
    canvas.drawLine(
      Offset(r * 2, h * 0.15),
      Offset(w - r * 2, h * 0.15),
      accent,
    );
    canvas.drawLine(
      Offset(r * 2, h * 0.85),
      Offset(w - r * 2, h * 0.85),
      accent,
    );
  }

  void _drawMedallion(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    bool dark,
  ) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + radius * 0.65, center.dy)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - radius * 0.65, center.dy)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: dark ? 0.12 : 0.18)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: dark ? 0.3 : 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    canvas.drawCircle(
      center,
      radius * 0.3,
      Paint()
        ..color = color.withValues(alpha: dark ? 0.2 : 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6,
    );
  }

  @override
  bool shouldRepaint(_SurahHeaderPainter old) =>
      primaryColor != old.primaryColor ||
      secondaryColor != old.secondaryColor ||
      isDark != old.isDark;
}

// ---------------------------------------------------------------------------
// CachedQuranPage — keep-alive wrapper for PageView
// ---------------------------------------------------------------------------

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
