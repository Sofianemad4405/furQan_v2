/// Domain entity for a Moshaf (recitation style/version)
class Moshaf {
  final int id;
  final String name;
  final String server;
  final int surahTotal;
  final int moshafType;

  /// Stored as formatted strings: ["001", "002", "114"]
  final List<String> availableSurahs;

  const Moshaf({
    required this.id,
    required this.name,
    required this.server,
    required this.surahTotal,
    required this.moshafType,
    required this.availableSurahs,
  });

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
    return '$server$formatted.mp3';
  }
}
