import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:qcf_quran/qcf_quran.dart';
import 'package:qcf_quran/src/header_widget.dart';
// ignore: implementation_imports
import 'package:qcf_quran/src/data/page_font_size.dart';
import 'package:furqan/features/reading/data/data_source/local/tajweed_local_data_source.dart';

/// A custom QCF page widget that renders Quran text with Tajweed coloring
/// Maintains the same layout and fonts as QcfPage but uses Tajweed database
class QcfTajweedPage extends StatelessWidget {
  /// The 1-based page number (1..604).
  final int pageNumber;

  /// Theme configuration for styling the page.
  final QcfThemeData theme;

  /// Optional font size override.
  final double? fontSize;

  /// Scaling factor for screen width/pixel density (default 1.0).
  final double sp;

  /// Scaling factor for screen height (default 1.0).
  final double h;

  /// Callback when a verse is tapped.
  final void Function(int surahNumber, int verseNumber)? onTap;

  /// Optional callback to customize verse background color dynamically.
  final Color? Function(int surahNumber, int verseNumber)? verseBackgroundColor;

  /// Data source for Tajweed text
  final TajweedLocalDataSource dataSource;

  const QcfTajweedPage({
    super.key,
    required this.pageNumber,
    required this.dataSource,
    this.theme = const QcfThemeData(),
    this.fontSize,
    this.sp = 1.0,
    this.h = 1.0,
    this.onTap,
    this.verseBackgroundColor,
  });

  /// Color mapping for Tajweed rules
  static const Map<String, Color> tajweedColors = {
    'ghunnah': Color(0xFF00A86B), // Green
    'qalqalah': Color(0xFF8A2BE2), // Purple
    'madda_normal': Color(0xFF2196F3), // Blue
    'madda_permissible': Color(0xFF64B5F6), // Light Blue
    'madda_necessary': Color(0xFF1565C0), // Dark Blue
    'madda_obligatory': Color(0xFF0D47A1), // Darker Blue
    'ham_wasl': Color(0xFF9E9E9E), // Grey
    'laam_shamsiyah': Color(0xFF9E9E9E), // Grey
    'idghaam_wo_ghunnah': Color(0xFF00A86B), // Green
    'idghaam_w_ghunnah': Color(0xFF00A86B), // Green
    'idghaam_mutajanisayn': Color(0xFF00A86B), // Green
    'idghaam_mutaqaribayn': Color(0xFF00A86B), // Green
    'ikhfa': Color(0xFFFF9800), // Orange
    'ikhfa_shafawi': Color(0xFFFF9800), // Orange
    'iqlab': Color(0xFFE91E63), // Pink
    'slnt': Color(0xFFBDBDBD), // Light Grey
  };

  @override
  Widget build(BuildContext context) {
    // Validate page number
    if (pageNumber < 1 || pageNumber > 604) {
      return Center(child: Text('Invalid page number: $pageNumber'));
    }

    return FutureBuilder<Map<int, Map<int, List<String>>>>(
      future: _loadPageTajweedData(pageNumber),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('Error loading Tajweed data'));
        }

        final surahAyahData = snapshot.data!;
        return _buildPage(context, surahAyahData);
      },
    );
  }

  /// Load Tajweed data for all surahs on this page
  Future<Map<int, Map<int, List<String>>>> _loadPageTajweedData(
    int pageNumber,
  ) async {
    final ranges = getPageData(pageNumber);
    final Map<int, Map<int, List<String>>> result = {};

    for (final r in ranges) {
      final surah = int.parse(r['surah'].toString());

      if (!result.containsKey(surah)) {
        // Load all ayahs for this surah from Tajweed database
        final ayahMap = await dataSource.getAyahsBySurah(surah);
        result[surah] = ayahMap;
      }
    }

    return result;
  }

  Widget _buildPage(
    BuildContext context,
    Map<int, Map<int, List<String>>> surahAyahData,
  ) {
    final ranges = getPageData(pageNumber);
    final pageFont = "QCF_P${pageNumber.toString().padLeft(3, '0')}";
    final baseFontSize = getFontSize(pageNumber, context) * sp;
    final screenSize = MediaQuery.of(context).size;
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;

    final verseSpans = <InlineSpan>[];

    // Add header spacing for pages 1 and 2
    if (pageNumber == 2 || pageNumber == 1) {
      verseSpans.add(
        WidgetSpan(
          child: SizedBox(height: screenSize.height * .175),
        ),
      );
    }

    for (final r in ranges) {
      final surah = int.parse(r['surah'].toString());
      final start = int.parse(r['start'].toString());
      final end = int.parse(r['end'].toString());

      for (int v = start; v <= end; v++) {
        // Add header and Basmala for first ayah
        if (v == start && v == 1) {
          if (theme.showHeader) {
            verseSpans.add(
              WidgetSpan(
                child: HeaderWidget(suraNumber: surah, theme: theme),
              ),
            );
          }
          if (theme.showBasmala && pageNumber != 1 && pageNumber != 187) {
            if (theme.basmalaBuilder != null) {
              verseSpans.add(
                WidgetSpan(
                  child: theme.basmalaBuilder!(surah),
                  alignment: PlaceholderAlignment.middle,
                ),
              );
              verseSpans.add(const TextSpan(text: "\n"));
            } else {
              if (surah != 97 && surah != 95) {
                verseSpans.add(
                  TextSpan(
                    text: " ﱁ  ﱂﱃﱄ\n",
                    style: TextStyle(
                      fontFamily: "QCF_P001",
                      package: 'qcf_quran',
                      fontSize: getScreenType(context) == ScreenType.large
                          ? theme.basmalaFontSizeLarge * sp
                          : theme.basmalaFontSizeSmall * sp,
                      color: theme.basmalaColor,
                    ),
                  ),
                );
              } else {
                verseSpans.add(
                  TextSpan(
                    text: "齃𧻓𥳐龎\n",
                    style: TextStyle(
                      fontFamily: "QCF_BSML",
                      package: 'qcf_quran',
                      fontSize: getScreenType(context) == ScreenType.large
                          ? theme.basmalaSpecialFontSizeLarge * sp
                          : theme.basmalaSpecialFontSizeSmall * sp,
                      color: theme.basmalaColor,
                    ),
                  ),
                );
              }
            }
          }
        }

        // Get Tajweed text for this ayah
        final ayahWords = surahAyahData[surah]?[v] ?? [];
        if (ayahWords.isEmpty) continue;

        // Gesture recognizer
        GestureRecognizer? recognizer;
        if (onTap != null) {
          recognizer = TapGestureRecognizer()
            ..onTap = () => onTap?.call(surah, v);
        }

        final verseBgColor = theme.verseBackgroundColor?.call(surah, v) ??
            verseBackgroundColor?.call(surah, v);

        // Build verse text with Tajweed coloring
        final verseTextSpans = _buildTajweedTextSpans(
          ayahWords,
          pageFont,
          theme.verseTextColor,
        );

        // Build verse number span
        InlineSpan verseNumberSpan;
        if (theme.verseNumberBuilder != null) {
          verseNumberSpan = theme.verseNumberBuilder!(
            surah,
            v,
            getVerseNumberQCF(surah, v),
          );
        } else {
          verseNumberSpan = TextSpan(
            text: getVerseNumberQCF(surah, v),
            style: TextStyle(
              fontFamily: pageFont,
              package: 'qcf_quran',
              color: theme.verseNumberColor,
              height: theme.verseNumberHeight * h,
              backgroundColor:
                  theme.verseNumberBackgroundColor ?? verseBgColor,
            ),
          );
        }

        // Add the verse with its spans
        verseSpans.add(
          TextSpan(
            recognizer: recognizer,
            style: verseBgColor != null
                ? TextStyle(backgroundColor: verseBgColor)
                : null,
            children: [...verseTextSpans, verseNumberSpan],
          ),
        );
      }
    }

    return Stack(
      children: [
        Scrollbar(
          child: SingleChildScrollView(
            child: SizedBox(
              height: screenSize.height,
              width: screenSize.width,
              child: ListView(
                shrinkWrap: true,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: EdgeInsets.zero,
                      child: Text.rich(
                        TextSpan(children: verseSpans),
                        locale: const Locale("ar"),
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: pageFont,
                          package: 'qcf_quran',
                          fontSize: isPortrait
                              ? baseFontSize
                              : (pageNumber == 1 || pageNumber == 2)
                                  ? 20 * sp
                                  : baseFontSize - (17 * sp),
                          height: isPortrait
                              ? (pageNumber == 1 || pageNumber == 2)
                                  ? 2.2 * h
                                  : theme.verseHeight * h
                              : (pageNumber == 1 || pageNumber == 2)
                                  ? 4 * h
                                  : 4 * h,
                          letterSpacing: theme.letterSpacing,
                          wordSpacing: theme.wordSpacing,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Parse Tajweed words and create colored TextSpans
  List<InlineSpan> _buildTajweedTextSpans(
    List<String> words,
    String fontFamily,
    Color defaultColor,
  ) {
    final List<InlineSpan> spans = [];

    for (int i = 0; i < words.length; i++) {
      final word = words[i];
      final wordSpans = _parseTajweedWord(word, fontFamily, defaultColor);
      spans.addAll(wordSpans);

      // Add space between words (except for the last word)
      if (i < words.length - 1) {
        spans.add(
          TextSpan(
            text: ' ',
            style: TextStyle(
              fontFamily: fontFamily,
              package: 'qcf_quran',
              color: defaultColor,
            ),
          ),
        );
      }
    }

    return spans;
  }

  /// Parse a single word with Tajweed markers
  List<InlineSpan> _parseTajweedWord(
    String word,
    String fontFamily,
    Color defaultColor,
  ) {
    final List<InlineSpan> spans = [];
    final RegExp rulePattern = RegExp(r'<rule class=([^>]+)>([^<]*)</rule>');

    int lastIndex = 0;

    for (final match in rulePattern.allMatches(word)) {
      // Add text before the match (normal text)
      if (match.start > lastIndex) {
        final normalText = word.substring(lastIndex, match.start);
        spans.add(
          TextSpan(
            text: normalText,
            style: TextStyle(
              fontFamily: fontFamily,
              package: 'qcf_quran',
              color: defaultColor,
            ),
          ),
        );
      }

      // Add the matched rule text with color
      final ruleName = match.group(1) ?? 'default';
      final ruleText = match.group(2) ?? '';
      final color = tajweedColors[ruleName] ?? defaultColor;

      spans.add(
        TextSpan(
          text: ruleText,
          style: TextStyle(
            fontFamily: fontFamily,
            package: 'qcf_quran',
            color: color,
          ),
        ),
      );

      lastIndex = match.end;
    }

    // Add remaining text after last match
    if (lastIndex < word.length) {
      final remainingText = word.substring(lastIndex);
      spans.add(
        TextSpan(
          text: remainingText,
          style: TextStyle(
            fontFamily: fontFamily,
            package: 'qcf_quran',
            color: defaultColor,
          ),
        ),
      );
    }

    return spans;
  }
}
