import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/basmala_widget.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/surah_header_widget.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/verse_frame_widget.dart';
import 'package:furqan/features/reading/data/data_source/local/tajweed_local_data_source.dart';
import 'package:furqan/features/reading/presentation/widgets/tajweed_text.dart';

/// A Quran page widget that renders text with Tajweed coloring.
/// Uses Amiri font (no QCF font dependency) with colored Tajweed markers,
/// surah headers, basmala, and inline verse-end markers.
class QcfTajweedPage extends StatefulWidget {
  final int pageNumber;
  final double? fontSize;
  final double sp;
  final double h;
  final void Function(int surahNumber, int verseNumber)? onTap;
  final Color? Function(int surahNumber, int verseNumber)? verseBackgroundColor;
  final TajweedLocalDataSource dataSource;
  final bool isDark;

  const QcfTajweedPage({
    super.key,
    required this.pageNumber,
    required this.dataSource,
    this.fontSize,
    this.sp = 1.0,
    this.h = 1.0,
    this.onTap,
    this.verseBackgroundColor,
    this.isDark = false,
  });

  /// Color mapping for Tajweed rules (Dar al-Ma'rifa palette).
  static const Map<String, Color> tajweedColors = TajweedText.tajweedColors;

  @override
  State<QcfTajweedPage> createState() => _QcfTajweedPageState();
}

class _QcfTajweedPageState extends State<QcfTajweedPage> {
  final List<GestureRecognizer> _recognizers = [];
  late Future<Map<int, Map<int, List<String>>>> _data = _loadPageTajweedData();

  @override
  void didUpdateWidget(QcfTajweedPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pageNumber != oldWidget.pageNumber ||
        widget.dataSource != oldWidget.dataSource) {
      _data = _loadPageTajweedData();
    }
  }

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  TapGestureRecognizer _createRecognizer(int surah, int ayah) {
    final r = TapGestureRecognizer()
      ..onTap = () => widget.onTap?.call(surah, ayah);
    _recognizers.add(r);
    return r;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.pageNumber < 1 || widget.pageNumber > 604) {
      return Center(child: Text('Invalid page number: ${widget.pageNumber}'));
    }

    return FutureBuilder<Map<int, Map<int, List<String>>>>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('Error loading Tajweed data'));
        }
        return _buildPage(context, snapshot.data!);
      },
    );
  }

  Future<Map<int, Map<int, List<String>>>> _loadPageTajweedData() async {
    final ranges = getPageData(widget.pageNumber);
    final source = widget.dataSource;
    final result = <int, Map<int, List<String>>>{};
    for (final range in ranges) {
      final surah = range['surah'] as int;
      result[surah] = await source.getAyahsBySurah(
        surah,
        start: range['start'] as int,
        end: range['end'] as int,
      );
    }
    return result;
  }

  Widget _buildPage(
    BuildContext context,
    Map<int, Map<int, List<String>>> surahAyahData,
  ) {
    // Clear old recognizers on every build.
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();

    final isDark = widget.isDark;
    final bgColor = isDark ? const Color(0xFF1A1A2E) : const Color(0xFFFEF8E2);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final ranges = getPageData(widget.pageNumber);

    final textScaler = MediaQuery.textScalerOf(context);

    return Container(
      color: bgColor,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final maxHeight = constraints.maxHeight;
          final horizontalPadding = maxWidth * 0.04;
          final verticalPadding = maxHeight * 0.01;
          final contentWidth = maxWidth - horizontalPadding * 2;
          final contentHeight = maxHeight - verticalPadding * 2;

          // Group the page into headers, basmalas and flowing verse blocks so
          // the same structure can be measured at different font sizes.
          final segments = <_PageSegment>[];
          var currentBlock = <_AyahRef>[];
          for (final range in ranges) {
            final surahNum = int.parse(range['surah'].toString());
            final startAyah = int.parse(range['start'].toString());
            final endAyah = int.parse(range['end'].toString());

            if (startAyah == 1) {
              if (currentBlock.isNotEmpty) {
                segments.add(_PageSegment.text(currentBlock));
                currentBlock = <_AyahRef>[];
              }
              segments.add(_PageSegment.header(surahNum));
              if (surahHasBasmala(surahNum)) {
                segments.add(const _PageSegment.basmala());
              }
            }

            for (int ayah = startAyah; ayah <= endAyah; ayah++) {
              final words = surahAyahData[surahNum]?[ayah] ?? const [];
              if (words.isEmpty) continue;
              currentBlock.add(_AyahRef(surahNum, ayah, words));
            }
          }
          if (currentBlock.isNotEmpty) {
            segments.add(_PageSegment.text(currentBlock));
          }

          final markerColor =
              isDark ? const Color(0xFF10B981) : const Color(0xFF065F46);

          List<InlineSpan> spansFor(
            List<_AyahRef> block,
            double fontSize, {
            bool interactive = false,
          }) {
            final spans = <InlineSpan>[];
            for (final ref in block) {
              final verseBgColor = interactive
                  ? widget.verseBackgroundColor?.call(ref.surah, ref.ayah)
                  : null;
              spans.add(
                TextSpan(
                  recognizer: interactive && widget.onTap != null
                      ? _createRecognizer(ref.surah, ref.ayah)
                      : null,
                  style: verseBgColor != null
                      ? TextStyle(backgroundColor: verseBgColor)
                      : null,
                  children:
                      _buildTajweedTextSpans(ref.words, textColor, fontSize),
                ),
              );
              spans.add(
                buildVerseMarkerSpan(
                  verseNumber: ref.ayah,
                  color: markerColor,
                  fontSize: fontSize,
                ),
              );
            }
            return spans;
          }

          final maxFontSize =
              (widget.fontSize ?? maxWidth * 0.052).clamp(16.0, 32.0);
          final baseFontSize = fitTajweedFontSize(
            maxFontSize: maxFontSize,
            availableHeight: contentHeight,
            measure: (fontSize) {
              var total = 0.0;
              for (final segment in segments) {
                switch (segment.kind) {
                  case _SegmentKind.header:
                    total += _headerHeight;
                  case _SegmentKind.basmala:
                    total += _basmalaHeight;
                  case _SegmentKind.text:
                    final painter = TextPainter(
                      text: TextSpan(
                        children: spansFor(segment.ayahs, fontSize),
                        style: _baseStyle(fontSize, textColor),
                      ),
                      textAlign: TextAlign.justify,
                      textDirection: TextDirection.rtl,
                      textScaler: textScaler,
                    )..layout(maxWidth: contentWidth);
                    total += painter.height;
                    painter.dispose();
                }
              }
              return total;
            },
          );

          final children = <Widget>[
            for (final segment in segments)
              switch (segment.kind) {
                _SegmentKind.header => SurahHeaderWidget(
                    surahNumber: segment.surah!,
                    height: _headerHeight,
                  ),
                _SegmentKind.basmala =>
                  const BasmalaWidget(height: _basmalaHeight),
                _SegmentKind.text => _buildTextBlock(
                    spansFor(segment.ayahs, baseFontSize, interactive: true),
                    textColor,
                    baseFontSize,
                  ),
              },
          ];

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              // The font is sized to fit the page; scrolling stays enabled as
              // a fallback so no verse is ever clipped (very small screens or
              // large accessibility text scales).
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static const double _headerHeight = 56;
  static const double _basmalaHeight = 48;

  TextStyle _baseStyle(double fontSize, Color color) => TextStyle(
        fontFamily: 'Amiri',
        fontSize: fontSize,
        color: color,
        height: 1.85,
      );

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

  static final RegExp _ayahNumeralWord = RegExp(
    r'^[\u0660-\u0669\u06F0-\u06F9\d]+$',
  );

  List<InlineSpan> _buildTajweedTextSpans(
    List<String> words,
    Color defaultColor,
    double fontSize,
  ) {
    final filtered = words
        .where((w) => !_ayahNumeralWord.hasMatch(w.trim()))
        .toList();
    final List<InlineSpan> spans = [];
    for (int i = 0; i < filtered.length; i++) {
      final word = filtered[i];
      final wordSpans = _parseTajweedWord(word, defaultColor, fontSize);
      spans.addAll(wordSpans);
      if (i < filtered.length - 1) {
        spans.add(
          TextSpan(
            text: ' ',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: fontSize,
              color: defaultColor,
              height: 1.85,
            ),
          ),
        );
      }
    }
    return spans;
  }

  List<InlineSpan> _parseTajweedWord(
    String word,
    Color defaultColor,
    double fontSize,
  ) {
    final List<InlineSpan> spans = [];
    final RegExp rulePattern = RegExp(r'<rule class=([^>]+)>([^<]*)</rule>');
    int lastIndex = 0;

    for (final match in rulePattern.allMatches(word)) {
      if (match.start > lastIndex) {
        spans.add(
          TextSpan(
            text: word.substring(lastIndex, match.start),
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: fontSize,
              color: defaultColor,
              height: 1.85,
            ),
          ),
        );
      }

      final ruleName = match.group(1) ?? 'default';
      final ruleText = match.group(2) ?? '';
      final color =
          QcfTajweedPage.tajweedColors[ruleName] ?? defaultColor;

      spans.add(
        TextSpan(
          text: ruleText,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: fontSize,
            color: color,
            height: 1.85,
          ),
        ),
      );
      lastIndex = match.end;
    }

    if (lastIndex < word.length) {
      spans.add(
        TextSpan(
          text: word.substring(lastIndex),
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: fontSize,
            color: defaultColor,
            height: 1.85,
          ),
        ),
      );
    }
    return spans;
  }
}

/// Returns the largest font size in `[minFontSize, maxFontSize]` whose
/// measured content height fits [availableHeight]. Falls back to
/// [minFontSize] when even that does not fit (the page then scrolls).
@visibleForTesting
double fitTajweedFontSize({
  required double maxFontSize,
  required double availableHeight,
  required double Function(double fontSize) measure,
  double minFontSize = 12,
}) {
  if (maxFontSize <= minFontSize) return maxFontSize;
  if (measure(maxFontSize) <= availableHeight) return maxFontSize;
  var lo = minFontSize;
  var hi = maxFontSize;
  for (var i = 0; i < 8 && hi - lo > 0.25; i++) {
    final mid = (lo + hi) / 2;
    if (measure(mid) <= availableHeight) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return lo;
}

enum _SegmentKind { header, basmala, text }

class _AyahRef {
  final int surah;
  final int ayah;
  final List<String> words;
  const _AyahRef(this.surah, this.ayah, this.words);
}

class _PageSegment {
  final _SegmentKind kind;
  final int? surah;
  final List<_AyahRef> ayahs;

  const _PageSegment.header(int this.surah)
      : kind = _SegmentKind.header,
        ayahs = const [];
  const _PageSegment.basmala()
      : kind = _SegmentKind.basmala,
        surah = null,
        ayahs = const [];
  _PageSegment.text(this.ayahs)
      : kind = _SegmentKind.text,
        surah = null;
}
