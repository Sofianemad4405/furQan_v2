import 'dart:convert';

import 'package:flutter/services.dart';

/// The printed line layout of the Madani Mushaf: 604 pages of 15 lines.
///
/// Built by `scripts/build_mushaf_layout.py` from the QCF v2 line data. The
/// page fonts draw each word for a fixed line, so the renderer must use these
/// line breaks instead of wrapping text itself.
sealed class MushafLine {
  const MushafLine();
}

class SurahHeaderLine extends MushafLine {
  final int surah;
  const SurahHeaderLine(this.surah);
}

class BasmalaLine extends MushafLine {
  const BasmalaLine();
}

class AyahTextLine extends MushafLine {
  final List<AyahSegment> segments;
  const AyahTextLine(this.segments);

  int get wordCount => segments.fold(0, (n, s) => n + s.words.length);
}

/// The words of one ayah that fall on one line. Each word is its QCF glyph
/// string, including any pause mark drawn above it.
class AyahSegment {
  final int surah;
  final int ayah;
  final List<String> words;
  const AyahSegment(this.surah, this.ayah, this.words);
}

class MushafLayout {
  static const assetPath = 'assets/quran/mushaf_layout.json';

  final List<List<MushafLine>> _pages;
  MushafLayout._(this._pages);

  static MushafLayout? _instance;
  static Future<MushafLayout>? _loading;

  /// The layout if it has been loaded, so pages can render without a frame of
  /// delay once the first one is shown.
  static MushafLayout? get loaded => _instance;

  static Future<MushafLayout> load({AssetBundle? bundle}) {
    if (_instance != null) return Future.value(_instance);
    return _loading ??= (bundle ?? rootBundle).loadString(assetPath).then((
      raw,
    ) {
      _instance = MushafLayout.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      _loading = null;
      return _instance!;
    });
  }

  factory MushafLayout.fromJson(Map<String, dynamic> json) {
    final pages = (json['pages'] as List)
        .map((page) {
          return (page as List)
              .map<MushafLine>((line) {
                final items = line as List;
                if (items.first == 'h') return SurahHeaderLine(items[1] as int);
                if (items.first == 'b') return const BasmalaLine();
                return AyahTextLine([
                  for (final seg in items.cast<List>())
                    AyahSegment(
                      seg[0] as int,
                      seg[1] as int,
                      (seg[2] as String).split(' '),
                    ),
                ]);
              })
              .toList(growable: false);
        })
        .toList(growable: false);
    return MushafLayout._(pages);
  }

  int get pageCount => _pages.length;

  /// Lines of [pageNumber], counted from 1.
  List<MushafLine> page(int pageNumber) => _pages[pageNumber - 1];
}
