import 'package:furqan/features/reading/domain/entities/tajweed_ayah.dart';

/// Entity representing a surah with Tajweed markers
class TajweedSurah {
  final int surahNumber;
  final String nameArabic;
  final String nameEnglish;
  final String revelationType;
  final int totalAyahs;
  final List<TajweedAyah> ayahs;

  const TajweedSurah({
    required this.surahNumber,
    required this.nameArabic,
    required this.nameEnglish,
    required this.revelationType,
    required this.totalAyahs,
    required this.ayahs,
  });

  /// Get the full continuous text of the surah with Tajweed markers
  String get fullText => ayahs.map((a) => '${a.text}${a.ayahSeparator}').join();

  @override
  String toString() => 'TajweedSurah($surahNumber: $nameEnglish)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TajweedSurah && surahNumber == other.surahNumber;

  @override
  int get hashCode => surahNumber.hashCode;
}
