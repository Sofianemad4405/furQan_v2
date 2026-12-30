/// The selected book must be downloaded before it can be read offline.
class TafsirNotDownloaded implements Exception {
  const TafsirNotDownloaded();
}

class VerseTafsirEntity {
  final int tafseerId;
  final String tafseerName;
  final String ayahUrl;
  final int ayahNumber;
  final String text;

  VerseTafsirEntity({
    required this.tafseerId,
    required this.tafseerName,
    required this.ayahUrl,
    required this.ayahNumber,
    required this.text,
  });
}
