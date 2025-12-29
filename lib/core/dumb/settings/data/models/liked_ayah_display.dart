class LikedAyahDisplay {
  final String surahIndex;
  final String surahName;
  final String surahNameAr;
  final int verseNumber;
  final String text;
  final String translation;
  bool isExpanded;

  LikedAyahDisplay({
    required this.surahIndex,
    required this.surahName,
    required this.surahNameAr,
    required this.verseNumber,
    required this.text,
    required this.translation,
    this.isExpanded = false,
  });
}
