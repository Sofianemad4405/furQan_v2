import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:furqan/features/quran_renderer/rendering/mushaf_layout.dart';

/// Sizes of one Mushaf page on a given screen.
///
/// QCF fonts are drawn so that every full line of a page has nearly the same
/// natural width. One font size therefore serves the whole page: it is the
/// largest size at which the typical line fits the width and all fifteen
/// lines plus the running head and folio fit the height.
class MushafPageGeometry {
  static const int linesPerPage = 15;

  /// Line pitch in em. The printed Mushaf sets 15 lines over about 26 em.
  static const double lineHeightEm = 1.75;

  /// Running head and folio heights, in em.
  static const double headEm = 1.1;
  static const double footEm = 1.0;

  /// Room left for spaces on a full line, as a share of its glyph width.
  static const double justifySlack = 0.06;

  /// A line narrower than this share of the typical line is centred, not
  /// justified (the last line of a surah, pages 1 and 2).
  static const double justifyMin = 0.85;

  /// Glyph width of a full printed line, in em. Every QCF page font is drawn
  /// to it within about 2%. Pages made of short lines (the last surahs) use
  /// it too, so their text is not set larger than the rest of the Mushaf.
  static const double fullLineEm = 16.2;

  final double fontSize;
  final double blockWidth;
  final List<bool> justify;
  final List<double> _naturalWidths; // in em

  MushafPageGeometry._(
    this.fontSize,
    this.blockWidth,
    this.justify,
    this._naturalWidths,
  );

  double get lineHeight => fontSize * lineHeightEm;
  double get headHeight => fontSize * headEm;
  double get footHeight => fontSize * footEm;

  /// Width a justified line is spread to. A line wider than the block keeps
  /// its natural width; the page then scales it down to fit.
  double lineWidth(int index) {
    final natural = _naturalWidths[index] * fontSize;
    return math.max(
      natural,
      math.min(blockWidth, natural * (1 + justifySlack)),
    );
  }

  // Keep only the most recent viewport for each page. Hiding the bars and
  // resizing the window can otherwise create a new entry on every frame.
  static final Map<String, (Size, MushafPageGeometry)> _cache = {};
  static final Map<String, List<double>> _widthCache = {};

  static MushafPageGeometry of({
    required int pageNumber,
    required List<MushafLine> lines,
    required String fontFamily,
    required Size available,
  }) {
    final key = '$pageNumber:$fontFamily';
    final cached = _cache[key];
    if (cached != null && cached.$1 == available) return cached.$2;
    final geometry = _compute(pageNumber, lines, fontFamily, available);
    _cache[key] = (available, geometry);
    return geometry;
  }

  static MushafPageGeometry _compute(
    int pageNumber,
    List<MushafLine> lines,
    String fontFamily,
    Size available,
  ) {
    final widths = _widthCache['$pageNumber:$fontFamily'] ??= [
      for (final line in lines)
        line is AyahTextLine ? _measureEm(line, fontFamily) : 0.0,
    ];
    final text = widths.where((w) => w > 0).toList()..sort();
    final widest = text.isEmpty ? 16.0 : text.last;
    // The typical full line: the median of lines close to the widest one.
    final full = text.where((w) => w >= widest * 0.8).toList();
    final typical = pageNumber <= 2
        ? widest
        : math.max(full[full.length ~/ 2], fullLineEm * 0.97);

    final byWidth = available.width / (typical * (1 + justifySlack));
    final byHeight =
        available.height / (linesPerPage * lineHeightEm + headEm + footEm);
    final fontSize = math.max(1.0, math.min(byWidth, byHeight));

    final justify = [
      for (final w in widths)
        pageNumber > 2 && w > 0 && w >= typical * justifyMin,
    ];
    return MushafPageGeometry._(
      fontSize,
      typical * (1 + justifySlack) * fontSize,
      justify,
      widths,
    );
  }

  /// Width of the line's glyphs without spaces, in em.
  static double _measureEm(AyahTextLine line, String fontFamily) {
    const size = 100.0;
    var total = 0.0;
    for (final segment in line.segments) {
      for (final word in segment.words) {
        final painter = TextPainter(
          text: TextSpan(
            text: word,
            style: TextStyle(fontFamily: fontFamily, fontSize: size, height: 1),
          ),
          textDirection: TextDirection.rtl,
        )..layout();
        total += painter.width;
        painter.dispose();
      }
    }
    return total / size;
  }
}
