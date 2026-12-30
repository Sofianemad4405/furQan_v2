import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:furqan/features/quran_renderer/rendering/mushaf_layout.dart';

/// How a verse on the page is marked.
enum AyahMark { none, highlighted, pressed, bookmarked }

/// One printed line of a Mushaf page, set in the page's QCF font.
///
/// A full line is justified: the words keep their designed shapes and the
/// spare width goes between them, as in the printed Mushaf. A short line (the
/// end of a surah) is centred with normal word spacing.
class MushafTextLine extends StatelessWidget {
  final AyahTextLine line;
  final String fontFamily;
  final double fontSize;
  final bool justify;
  final Color color;
  final Color highlightColor;
  final AyahMark Function(int surah, int ayah) markOf;
  final void Function(int surah, int ayah)? onAyahLongPress;
  final void Function(int surah, int ayah)? onAyahPressChanged;

  const MushafTextLine({
    super.key,
    required this.line,
    required this.fontFamily,
    required this.fontSize,
    required this.justify,
    required this.color,
    required this.highlightColor,
    required this.markOf,
    this.onAyahLongPress,
    this.onAyahPressChanged,
  });

  /// Gap between words on a centred line, in em.
  static const double centredWordGap = 0.18;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      height: 1,
      color: color,
      letterSpacing: 0,
      wordSpacing: 0,
    );
    final words = <Widget>[];
    for (final segment in line.segments) {
      final mark = markOf(segment.surah, segment.ayah);
      for (final word in segment.words) {
        words.add(
          _Word(
            text: word,
            style: style,
            background: switch (mark) {
              AyahMark.highlighted ||
              AyahMark.pressed => highlightColor.withValues(alpha: 0.32),
              AyahMark.bookmarked => highlightColor.withValues(alpha: 0.16),
              AyahMark.none => null,
            },
            onLongPress: onAyahLongPress == null
                ? null
                : () {
                    HapticFeedback.mediumImpact();
                    onAyahLongPress!(segment.surah, segment.ayah);
                  },
            onPressChanged: onAyahPressChanged == null
                ? null
                : (down) => onAyahPressChanged!(
                    down ? segment.surah : 0,
                    down ? segment.ayah : 0,
                  ),
          ),
        );
      }
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        mainAxisAlignment: justify
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: justify
            ? words
            : [
                for (var i = 0; i < words.length; i++) ...[
                  if (i > 0) SizedBox(width: fontSize * centredWordGap),
                  words[i],
                ],
              ],
      ),
    );
  }
}

class _Word extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Color? background;
  final VoidCallback? onLongPress;
  final ValueChanged<bool>? onPressChanged;

  const _Word({
    required this.text,
    required this.style,
    this.background,
    this.onLongPress,
    this.onPressChanged,
  });

  @override
  Widget build(BuildContext context) {
    final glyphs = Text(
      text,
      style: style,
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.rtl,
      softWrap: false,
      // The glyphs carry no readable text; the page exposes the ayahs to
      // screen readers as Unicode instead.
      semanticsLabel: '',
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: onLongPress,
      onLongPressDown: onPressChanged == null
          ? null
          : (_) => onPressChanged!(true),
      onLongPressEnd: onPressChanged == null
          ? null
          : (_) => onPressChanged!(false),
      onLongPressCancel: onPressChanged == null
          ? null
          : () => onPressChanged!(false),
      child: background == null
          ? glyphs
          : DecoratedBox(
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(2),
              ),
              child: glyphs,
            ),
    );
  }
}
