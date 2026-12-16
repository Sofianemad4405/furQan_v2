/// Domain entity for a Moshaf (recitation style/version)
class Moshaf {
  final int id;
  final String name;
  final String nameAr;
  final String server;
  final int surahTotal;
  final int moshafType;

  /// Stored as formatted strings: ["001", "002", "114"]
  final List<String> availableSurahs;

  const Moshaf({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.server,
    required this.surahTotal,
    required this.moshafType,
    required this.availableSurahs,
  });

  /// Get the localized name based on language code
  String getLocalizedName(String languageCode) {
    return languageCode == 'ar' ? nameAr : name;
  }

  /// Check if a specific surah is available in this moshaf
  bool isSurahAvailable(int surahNumber) {
    final formatted = surahNumber.toString().padLeft(3, '0');
    return availableSurahs.contains(formatted);
  }

  /// Get the audio URL for a specific surah
  /// Returns null if the surah is not available
  String? getSurahAudioUrl(int surahNumber) {
    if (!isSurahAvailable(surahNumber)) {
      return null;
    }
    final formatted = surahNumber.toString().padLeft(3, '0');
    final base = server.endsWith('/') ? server : '$server/';
    return '$base$formatted.mp3';
  }
}
