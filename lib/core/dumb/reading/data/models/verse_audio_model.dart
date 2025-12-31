class VerseAudioModel {
  final int verseNumber;
  final String fileName;
  final String path;

  VerseAudioModel({
    required this.verseNumber,
    required this.fileName,
    required this.path,
  });

  factory VerseAudioModel.fromJson({
    required String surahIndex,
    required String verseKey,
    required Map<String, dynamic> json,
  }) {
    final verseNumber = int.parse(verseKey.replaceAll('verse_', ''));

    return VerseAudioModel(
      verseNumber: verseNumber,
      fileName: json['file'],
      path: 'assets/quran/audio/surah_$surahIndex/${json['file']}',
    );
  }
}
