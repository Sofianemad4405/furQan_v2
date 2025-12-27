class VerseView {
  final String surahIndex;
  final String verseKey; // verse_1
  final String arabic;
  final String translation;
  final String? audioPath;
  final bool isLiked;

  VerseView({
    required this.surahIndex,
    required this.verseKey,
    required this.arabic,
    required this.translation,
    this.audioPath,
    required this.isLiked,
  });
}
