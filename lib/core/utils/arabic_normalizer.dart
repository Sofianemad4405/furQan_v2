/// Utility class for Arabic text normalization.
/// Used for search to ignore diacritics and normalize letter forms.
class ArabicNormalizer {
  // Comprehensive set of Arabic diacritical marks (tashkeel) to remove
  // Includes all harakat, tanween, shadda, sukun, and Quranic marks
  static final RegExp _diacriticsRegex = RegExp(
    '[\u064B-\u065F\u0610-\u061A\u06D6-\u06DC\u06DF-\u06E8\u06EA-\u06ED\u0670\u08D4-\u08E1\u08E3-\u08FF\uFE70-\uFE7F]',
  );

  // Tatweel (kashida) character
  static const String _tatweel = '\u0640';

  // Small high letters and other marks to remove
  static final RegExp _smallLettersRegex = RegExp(
    '[\u06E5\u06E6\u06D6-\u06DC\u06DF-\u06E4\u06E7\u06E8\u06EA-\u06ED]',
  );

  // Letter normalization map
  static const Map<String, String> _letterNormalization = {
    // Alef forms -> Alef
    '\u0622': '\u0627', // آ -> ا (Alef Madda)
    '\u0623': '\u0627', // أ -> ا (Alef Hamza Above)
    '\u0625': '\u0627', // إ -> ا (Alef Hamza Below)
    '\u0671': '\u0627', // ٱ -> ا (Alef Wasla)
    '\u0672': '\u0627', // ٲ -> ا (Alef Wavy Hamza Above)
    '\u0673': '\u0627', // ٳ -> ا (Alef Wavy Hamza Below)
    '\u0675': '\u0627', // ٵ -> ا (High Hamza Alef)

    // Alef Maksura -> Ya
    '\u0649': '\u064A', // ى -> ي

    // Teh Marbuta -> Heh
    '\u0629': '\u0647', // ة -> ه

    // Waw with Hamza -> Waw
    '\u0624': '\u0648', // ؤ -> و

    // Ya with Hamza -> Ya
    '\u0626': '\u064A', // ئ -> ي
  };

  /// Normalizes Arabic text for search purposes.
  /// Removes diacritics, normalizes letter forms, removes tatweel.
  static String normalize(String text) {
    if (text.isEmpty) return text;

    // First pass: remove all diacritical marks using regex
    String result = text.replaceAll(_diacriticsRegex, '');
    
    // Remove small letters and Quranic marks
    result = result.replaceAll(_smallLettersRegex, '');
    
    // Remove tatweel
    result = result.replaceAll(_tatweel, '');

    // Second pass: normalize letter forms
    final buffer = StringBuffer();
    for (int i = 0; i < result.length; i++) {
      final char = result[i];
      buffer.write(_letterNormalization[char] ?? char);
    }

    return buffer.toString();
  }

  /// Checks if a character is Arabic
  static bool isArabic(String char) {
    if (char.isEmpty) return false;
    final code = char.codeUnitAt(0);
    // Arabic Unicode block ranges
    return (code >= 0x0600 && code <= 0x06FF) || // Arabic
        (code >= 0x0750 && code <= 0x077F) || // Arabic Supplement
        (code >= 0x08A0 && code <= 0x08FF) || // Arabic Extended-A
        (code >= 0xFB50 && code <= 0xFDFF) || // Arabic Presentation Forms-A
        (code >= 0xFE70 && code <= 0xFEFF); // Arabic Presentation Forms-B
  }

  /// Checks if text contains Arabic characters
  static bool containsArabic(String text) {
    for (int i = 0; i < text.length; i++) {
      if (isArabic(text[i])) return true;
    }
    return false;
  }
}
