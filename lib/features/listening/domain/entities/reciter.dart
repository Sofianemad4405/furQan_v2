import 'package:furqan/features/listening/domain/entities/moshaf.dart';

/// Domain entity for a Quran reciter
class Reciter {
  final int id;
  final String name;
  final String nameAr;
  final String letter;
  final String letterAr;
  final DateTime date;
  final List<Moshaf> moshafList;

  const Reciter({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.letter,
    required this.letterAr,
    required this.date,
    required this.moshafList,
  });

  /// Get the number of available recitation styles
  int get recitationsCount => moshafList.length;

  /// Get the localized name based on language code
  String getLocalizedName(String languageCode) {
    return languageCode == 'ar' ? nameAr : name;
  }

  /// Get the localized letter based on language code
  String getLocalizedLetter(String languageCode) {
    return languageCode == 'ar' ? letterAr : letter;
  }

  /// Get all moshafs that have a specific surah available
  List<Moshaf> getMoshafsWithSurah(int surahNumber) {
    return moshafList.where((m) => m.isSurahAvailable(surahNumber)).toList();
  }

  /// Check if any moshaf has the specified surah
  bool hasSurah(int surahNumber) {
    return moshafList.any((m) => m.isSurahAvailable(surahNumber));
  }

  /// Prefer the current recording and skip unavailable surahs in either direction.
  ({int number, Moshaf moshaf})? adjacentSurah(
    int current, {
    required bool forward,
    Moshaf? preferred,
  }) {
    final step = forward ? 1 : -1;
    for (var n = current + step; n >= 1 && n <= 114; n += step) {
      final recording = recordingFor(n, preferred: preferred);
      if (recording != null) return (number: n, moshaf: recording);
    }
    return null;
  }

  Moshaf? recordingFor(int number, {Moshaf? preferred}) {
    if (preferred != null && preferred.isSurahAvailable(number)) {
      return preferred;
    }
    return moshafList
        .where((recording) => recording.isSurahAvailable(number))
        .firstOrNull;
  }
}
