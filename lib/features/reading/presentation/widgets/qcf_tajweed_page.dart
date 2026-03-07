import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/basmala_widget.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/surah_header_widget.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/verse_frame_widget.dart';
import 'package:furqan/features/reading/data/data_source/local/tajweed_local_data_source.dart';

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

  /// Color mapping for Tajweed rules
  static const Map<String, Color> tajweedColors = {
    'ghunnah': Color(0xFF00A86B),
    'qalqalah': Color(0xFF8A2BE2),
    'madda_normal': Color(0xFF2196F3),
    'madda_permissible': Color(0xFF64B5F6),
    'madda_necessary': Color(0xFF1565C0),
    'madda_obligatory': Color(0xFF0D47A1),
    'ham_wasl': Color(0xFF9E9E9E),
    'laam_shamsiyah': Color(0xFF9E9E9E),
    'idghaam_wo_ghunnah': Color(0xFF00A86B),
    'idghaam_w_ghunnah': Color(0xFF00A86B),
    'idghaam_mutajanisayn': Color(0xFF00A86B),
    'idghaam_mutaqaribayn': Color(0xFF00A86B),
    'ikhfa': Color(0xFFFF9800),
    'ikhfa_shafawi': Color(0xFFFF9800),
    'iqlab': Color(0xFFE91E63),
    'slnt': Color(0xFFBDBDBD),
  };

  @override
  State<QcfTajweedPage> createState() => _QcfTajweedPageState();
}

class _QcfTajweedPageState extends State<QcfTajweedPage> {
  final List<GestureRecognizer> _recognizers = [];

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
      future: _loadPageTajweedData(widget.pageNumber),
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

  Future<Map<int, Map<int, List<String>>>> _loadPageTajweedData(
    int pageNumber,
  ) async {
    final ranges = getPageData(pageNumber);
    final Map<int, Map<int, List<String>>> result = {};
    for (final r in ranges) {
      final surah = int.parse(r['surah'].toString());
      if (!result.containsKey(surah)) {
        final ayahMap = await widget.dataSource.getAyahsBySurah(surah);
        result[surah] = ayahMap;
      }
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

    return Container(
      color: bgColor,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final maxHeight = constraints.maxHeight;
          final baseFontSize = (maxWidth * 0.052).clamp(16.0, 32.0);

          final children = <Widget>[];
          final currentSpans = <InlineSpan>[];
          int? currentFlowSurah;

          for (final range in ranges) {
            final surahNum = int.parse(range['surah'].toString());
            final startAyah = int.parse(range['start'].toString());
            final endAyah = int.parse(range['end'].toString());
            final surahStarts = startAyah == 1;

            if (surahStarts) {
              if (currentSpans.isNotEmpty) {
                children.add(
                  _buildTextBlock(currentSpans, textColor, baseFontSize),
                );
                currentSpans.clear();
              }

              children.add(
                SurahHeaderWidget(
                  surahNumber: surahNum,
                ),
              );

              if (surahHasBasmala(surahNum)) {
                children.add(
                  const BasmalaWidget(),
                );
              }
              currentFlowSurah = surahNum;
            } else if (currentFlowSurah != surahNum) {
              currentFlowSurah = surahNum;
            }

            for (int ayah = startAyah; ayah <= endAyah; ayah++) {
              final ayahWords = surahAyahData[surahNum]?[ayah] ?? [];
              if (ayahWords.isEmpty) continue;

              final verseBgColor =
                  widget.verseBackgroundColor?.call(surahNum, ayah);

              final verseTextSpans = _buildTajweedTextSpans(
                ayahWords,
                textColor,
                baseFontSize,
              );

              final recognizer = widget.onTap != null
                  ? _createRecognizer(surahNum, ayah)
                  : null;

              currentSpans.add(
                TextSpan(
                  recognizer: recognizer,
                  style: verseBgColor != null
                      ? TextStyle(backgroundColor: verseBgColor)
                      : null,
                  children: verseTextSpans,
                ),
              );

              // End-of-ayah marker
              currentSpans.add(
                buildVerseMarkerSpan(
                  verseNumber: ayah,
                  color: isDark
                      ? const Color(0xFF10B981)
                      : const Color(0xFF065F46),
                  fontSize: baseFontSize,
                ),
              );
            }
          }

          if (currentSpans.isNotEmpty) {
            children.add(
              _buildTextBlock(currentSpans, textColor, baseFontSize),
            );
          }

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: maxWidth * 0.04,
                vertical: maxHeight * 0.01,
              ),
              child: Column(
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
              ),
            ),
          );
        },
      ),
    );
  }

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

  List<InlineSpan> _buildTajweedTextSpans(
    List<String> words,
    Color defaultColor,
    double fontSize,
  ) {
    final List<InlineSpan> spans = [];
    for (int i = 0; i < words.length; i++) {
      final word = words[i];
      final wordSpans = _parseTajweedWord(word, defaultColor, fontSize);
      spans.addAll(wordSpans);
      if (i < words.length - 1) {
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
