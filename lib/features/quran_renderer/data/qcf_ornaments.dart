/// Glyphs of the QCF2BSML font: surah names, juz names and the basmala, drawn
/// in the same calligraphy as the Mushaf pages.
///
/// These code points are private-use or CJK-compatibility characters, which
/// Unicode lays out left to right. A string of several glyphs must therefore
/// list them in visual order from left to right.
library;

/// Font family of the ornament glyphs (declared in pubspec.yaml).
const String kQcfOrnamentFamily = 'QCF2BSML';

/// "سورة <name>" for [surah] 1–114.
String surahNameGlyph(int surah) =>
    String.fromCharCode(0xF100 + surah.clamp(1, 114) - 1);

/// "الجزء <ordinal>" for [juz] 1–30.
String juzGlyph(int juz) => String.fromCharCode(0xF1D8 + juz.clamp(1, 30) - 1);

/// بسم الله الرحمن الرحيم, left to right: الرحيم الرحمن الله بسم.
// Escaped on purpose: these are CJK compatibility characters, which Unicode
// normalisation (in editors and tools) silently replaces with other ones.
const String basmalaGlyphs = '\uFAD8\uFAD7\uFAD6\uFAD5';
