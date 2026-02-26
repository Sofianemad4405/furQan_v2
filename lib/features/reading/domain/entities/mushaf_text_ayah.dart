/// Represents a single ayah in the Mushaf Text View
class MushafTextAyah {
  final int surahNumber;
  final String surahNameArabic;
  final String surahNameEnglish;
  final int ayahNumber;
  final String arabicText;
  final String translationText;
  final int globalIndex; // Unique index across all Quran for efficient lookups

  const MushafTextAyah({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.surahNameEnglish,
    required this.ayahNumber,
    required this.arabicText,
    required this.translationText,
    required this.globalIndex,
  });

  /// Converts to standard Verse for sharing compatibility
  bool get isFirstAyahOfSurah => ayahNumber == 1;

  /// Returns the ayah separator with Arabic number
  String get ayahSeparator => ' ۝${_toArabicNumber(ayahNumber)} ';

  /// Display reference (e.g., "الفاتحة ٧")
  String get arabicReference =>
      '$surahNameArabic ${_toArabicNumber(ayahNumber)}';

  /// Display reference (e.g., "Al-Fatihah 7")
  String get englishReference => '$surahNameEnglish $ayahNumber';

  String _toArabicNumber(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((digit) {
      final index = int.tryParse(digit);
      return index != null ? arabicDigits[index] : digit;
    }).join();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MushafTextAyah &&
          runtimeType == other.runtimeType &&
          surahNumber == other.surahNumber &&
          ayahNumber == other.ayahNumber;

  @override
  int get hashCode => surahNumber.hashCode ^ ayahNumber.hashCode;
}
