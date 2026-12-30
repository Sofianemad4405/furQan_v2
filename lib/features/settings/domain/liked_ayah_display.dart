class LikedAyahDisplay {
  final String surahIndex;
  final String surahName;
  final String surahNameAr;
  final int verseNumber;
  final String text;
  final String translation;
  final String? reciterId;
  bool isExpanded;

  LikedAyahDisplay({
    required this.surahIndex,
    required this.surahName,
    required this.surahNameAr,
    required this.verseNumber,
    required this.text,
    required this.translation,
    this.reciterId,
    this.isExpanded = false,
  });
}
