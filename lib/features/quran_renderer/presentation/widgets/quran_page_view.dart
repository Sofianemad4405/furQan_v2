import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/quran_renderer/rendering/mushaf_layout.dart';
import 'package:furqan/features/quran_renderer/rendering/mushaf_page_themes.dart';
import 'package:furqan/features/quran_renderer/rendering/qcf_font_loader.dart';
import 'package:furqan/features/quran_renderer/rendering/qcf_ornaments.dart';
import 'package:furqan/core/quran/quran_data_service.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/basmala_widget.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/mushaf_page_geometry.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/mushaf_text_line.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/surah_header_widget.dart';

/// Callback for verse long-press.
typedef OnVerseTap = void Function(int surahNumber, int verseNumber);

/// One page of the Madani Mushaf, laid out line for line like the print.
///
/// The words and line breaks come from [MushafLayout]; each page is drawn in
/// its own QCF font. The whole page uses one font size, chosen so all fifteen
/// lines fit the screen, and full lines are justified between the margins.
class QuranPageView extends StatefulWidget {
  final int pageNumber;

  /// Theme index into [MushafPageTheme.all].
  final int themeIndex;

  /// Surah and ayah to highlight (search result, audio playback).
  final int? highlightSurah;
  final int? highlightAyah;

  /// Called on long-press of a verse.
  final OnVerseTap? onVerseLongPress;

  /// Bookmarked ayahs, as `'surah:ayah'`.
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

class _QuranPageViewState extends State<QuranPageView> {
  String? _fontFamily;
  MushafLayout? _layout = MushafLayout.loaded;
  bool _failed = false;
  String _pressed = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(QuranPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber) {
      _pressed = '';
      _load();
    }
  }

  Future<void> _load() async {
    final page = widget.pageNumber;
    // Keep showing the current page until the new font is ready, so paging
    // never flashes an empty frame.
    final cached = QcfFontLoader.instance.getFontFamilySync(page);
    if (cached != null && _layout != null) {
      if (_fontFamily != cached) setState(() => _fontFamily = cached);
    } else {
      try {
        final results = await Future.wait([
          QcfFontLoader.instance.loadPageFont(page),
          MushafLayout.load(),
        ]);
        if (!mounted || widget.pageNumber != page) return;
        setState(() {
          _fontFamily = results[0] as String;
          _layout = results[1] as MushafLayout;
          _failed = !QcfFontLoader.instance.isLoaded(page);
        });
      } catch (_) {
        if (mounted) setState(() => _failed = true);
      }
    }
  }

  AyahMark _markOf(int surah, int ayah) {
    if (widget.highlightSurah == surah && widget.highlightAyah == ayah) {
      return AyahMark.highlighted;
    }
    final key = '$surah:$ayah';
    if (_pressed == key) return AyahMark.pressed;
    if (widget.bookmarkedAyahs?.contains(key) ?? false) {
      return AyahMark.bookmarked;
    }
    return AyahMark.none;
  }

  @override
  Widget build(BuildContext context) {
    final theme = MushafPageTheme.of(widget.themeIndex);
    final family = _fontFamily;
    final layout = _layout;

    Widget body;
    if (_failed) {
      body = Center(
        child: Text(
          'تعذّر عرض الصفحة',
          style: TextStyle(color: theme.muted, fontSize: 14),
        ),
      );
    } else if (family == null || layout == null) {
      body = const SizedBox.expand();
    } else {
      body = LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          // Page margins, as on paper: the text never runs to the screen edge.
          final margin = Size(
            (size.width * 0.04).clamp(10.0, 32.0),
            (size.height * 0.015).clamp(6.0, 24.0),
          );
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: margin.width,
              vertical: margin.height,
            ),
            child: _buildPage(
              layout,
              family,
              theme,
              Size(
                size.width - 2 * margin.width,
                size.height - 2 * margin.height,
              ),
            ),
          );
        },
      );
    }

    return ColoredBox(
      color: theme.background,
      child: SafeArea(child: body),
    );
  }

  Widget _buildPage(
    MushafLayout layout,
    String family,
    MushafPageTheme theme,
    Size size,
  ) => _MushafPage(
    pageNumber: widget.pageNumber,
    lines: layout.page(widget.pageNumber),
    fontFamily: family,
    size: size,
    theme: theme,
    markOf: _markOf,
    onAyahLongPress: widget.onVerseLongPress,
    onAyahPressChanged: (surah, ayah) =>
        setState(() => _pressed = surah == 0 ? '' : '$surah:$ayah'),
  );
}

class _MushafPage extends StatelessWidget {
  final int pageNumber;
  final List<MushafLine> lines;
  final String fontFamily;
  final Size size;
  final MushafPageTheme theme;
  final AyahMark Function(int surah, int ayah) markOf;
  final OnVerseTap? onAyahLongPress;
  final void Function(int surah, int ayah) onAyahPressChanged;

  const _MushafPage({
    required this.pageNumber,
    required this.lines,
    required this.fontFamily,
    required this.size,
    required this.theme,
    required this.markOf,
    required this.onAyahLongPress,
    required this.onAyahPressChanged,
  });

  @override
  Widget build(BuildContext context) {
    final geometry = MushafPageGeometry.of(
      pageNumber: pageNumber,
      lines: lines,
      fontFamily: fontFamily,
      available: size,
    );
    final firstSurah = _firstSurah();

    return Semantics(
      container: true,
      label: _readableText(),
      child: Center(
        child: SizedBox(
          width: geometry.blockWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _RunningHead(
                surah: firstSurah,
                juz: _firstJuz(),
                height: geometry.headHeight,
                theme: theme,
              ),
              // Pages 1 and 2 hold a short centred block, as in the print.
              SizedBox(
                height: geometry.lineHeight * MushafPageGeometry.linesPerPage,
                child: Column(
                  mainAxisAlignment: pageNumber <= 2
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    for (var i = 0; i < lines.length; i++)
                      SizedBox(
                        height: geometry.lineHeight,
                        child: _buildLine(lines[i], geometry, i),
                      ),
                  ],
                ),
              ),
              _Folio(
                pageNumber: pageNumber,
                height: geometry.footHeight,
                theme: theme,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLine(MushafLine line, MushafPageGeometry geometry, int index) {
    return switch (line) {
      SurahHeaderLine(:final surah) => SurahHeaderWidget(
        surahNumber: surah,
        themeIndex: theme.index,
        height: geometry.lineHeight,
      ),
      BasmalaLine() => BasmalaWidget(
        themeIndex: theme.index,
        height: geometry.lineHeight,
      ),
      AyahTextLine() => Center(
        child: FittedBox(
          // A few printed lines run slightly wider than the rest.
          fit: BoxFit.scaleDown,
          // A glyph can round slightly wider at the final font size. Let the
          // row take its natural width and let FittedBox scale the whole line.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: geometry.justify[index] ? geometry.lineWidth(index) : 0,
            ),
            child: MushafTextLine(
              line: line,
              fontFamily: fontFamily,
              fontSize: geometry.fontSize,
              justify: geometry.justify[index],
              color: theme.ink,
              highlightColor: theme.highlight,
              markOf: markOf,
              onAyahLongPress: onAyahLongPress,
              onAyahPressChanged: onAyahPressChanged,
            ),
          ),
        ),
      ),
    };
  }

  int _firstSurah() {
    for (final line in lines) {
      if (line is AyahTextLine) return line.segments.first.surah;
      if (line is SurahHeaderLine) return line.surah;
    }
    return 1;
  }

  int _firstJuz() {
    for (final line in lines) {
      if (line is AyahTextLine) {
        final s = line.segments.first;
        return getJuzNumber(s.surah, s.ayah);
      }
    }
    return 1;
  }

  /// The page as Unicode text, for screen readers.
  String _readableText() {
    final seen = <String>{};
    final buffer = StringBuffer('الصفحة ${_arabicDigits(pageNumber)}. ');
    for (final line in lines) {
      if (line is! AyahTextLine) continue;
      for (final s in line.segments) {
        if (seen.add('${s.surah}:${s.ayah}')) {
          buffer.write('${getVerse(s.surah, s.ayah)} ');
        }
      }
    }
    return buffer.toString();
  }
}

/// The line above the text: surah name on the right, juz on the left, as
/// printed at the head of every Mushaf page.
class _RunningHead extends StatelessWidget {
  final int surah;
  final int juz;
  final double height;
  final MushafPageTheme theme;

  const _RunningHead({
    required this.surah,
    required this.juz,
    required this.height,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: kQcfOrnamentFamily,
      fontSize: height * 0.62,
      height: 1,
      color: theme.muted,
    );
    return ExcludeSemantics(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: theme.rule, width: 0.5)),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                surahNameGlyph(surah),
                textScaler: TextScaler.noScaling,
                style: style,
              ),
              Text(
                juzGlyph(juz),
                textScaler: TextScaler.noScaling,
                // Juz glyphs are drawn at about 55% of the surah names' size.
                style: style.copyWith(fontSize: style.fontSize! * 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The page number under the text.
class _Folio extends StatelessWidget {
  final int pageNumber;
  final double height;
  final MushafPageTheme theme;

  const _Folio({
    required this.pageNumber,
    required this.height,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: Center(
          child: Text(
            _arabicDigits(pageNumber),
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: FurqanType.arabicFamily,
              fontSize: (height * 0.5).clamp(9.0, 16.0),
              height: 1,
              color: theme.muted,
            ),
          ),
        ),
      ),
    );
  }
}

String _arabicDigits(int n) => n
    .toString()
    .split('')
    .map((d) => String.fromCharCode(0x0660 + int.parse(d)))
    .join();
