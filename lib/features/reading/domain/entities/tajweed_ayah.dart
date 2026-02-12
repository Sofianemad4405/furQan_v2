/// Entity representing a single ayah with Tajweed markers
class TajweedAyah {
  final int surahNumber;
  final int ayahNumber;
  final String text;
  final List<String> words;

  const TajweedAyah({
    required this.surahNumber,
    required this.ayahNumber,
    required this.text,
    required this.words,
  });

  /// Get the ayah number in Arabic numerals
  String get arabicAyahNumber {
    const arabicNumerals = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return ayahNumber.toString().split('').map((digit) {
      final index = int.parse(digit);
      return arabicNumerals[index];
    }).join();
  }

  /// Get ayah separator with the ayah number
  String get ayahSeparator => ' ﴿$arabicAyahNumber﴾ ';

  @override
  String toString() => 'TajweedAyah($surahNumber:$ayahNumber)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TajweedAyah &&
          surahNumber == other.surahNumber &&
          ayahNumber == other.ayahNumber;

  @override
  int get hashCode => surahNumber.hashCode ^ ayahNumber.hashCode;
}
