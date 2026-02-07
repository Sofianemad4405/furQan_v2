import 'package:furqan/features/reading/domain/entities/uthmani_ayah.dart';

/// Entity representing a surah in Uthmani script
class UthmaniSurah {
  final int surahNumber;
  final String nameArabic;
  final String nameEnglish;
  final String revelationType;
  final int totalAyahs;
  final List<UthmaniAyah> ayahs;

  const UthmaniSurah({
    required this.surahNumber,
    required this.nameArabic,
    required this.nameEnglish,
    required this.revelationType,
    required this.totalAyahs,
    required this.ayahs,
  });

  /// Get the full continuous text of the surah
  String get fullText => ayahs.map((a) => '${a.text}${a.ayahSeparator}').join();

  @override
  String toString() => 'UthmaniSurah($surahNumber: $nameEnglish)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UthmaniSurah && surahNumber == other.surahNumber;

  @override
  int get hashCode => surahNumber.hashCode;
}
