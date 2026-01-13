import 'package:furqan/core/dumb/reading/domain/entities/mushaf_text_ayah.dart';

/// Represents a Surah with all its ayahs for Mushaf Text View
class MushafTextSurah {
  final int surahNumber;
  final String index;
  final String nameArabic;
  final String nameEnglish;
  final String revelationType; // Meccan or Medinan
  final int totalAyahs;
  final List<MushafTextAyah> ayahs;
  final int startGlobalIndex; // First ayah's global index

  const MushafTextSurah({
    required this.surahNumber,
    required this.index,
    required this.nameArabic,
    required this.nameEnglish,
    required this.revelationType,
    required this.totalAyahs,
    required this.ayahs,
    required this.startGlobalIndex,
  });

  /// Whether this is a Meccan surah
  bool get isMeccan => revelationType.toLowerCase().contains('meccan') || 
                        revelationType.toLowerCase().contains('mecca') ||
                        revelationType.toLowerCase().contains('makkiy');

  /// Builds the continuous Arabic text with ayah separators
  String get continuousArabicText {
    return ayahs.map((ayah) => '${ayah.arabicText}${ayah.ayahSeparator}').join();
  }
}
