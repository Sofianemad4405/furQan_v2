class Verse {
  final int verseNumber;
  final String text; // Arabic text
  final String translation; // English translation
  final bool isLiked;

  Verse({
    required this.verseNumber,
    required this.text,
    required this.translation,
    required this.isLiked,
  });

  Verse copyWith({bool? isLiked}) {
    return Verse(
      verseNumber: verseNumber,
      text: text,
      translation: translation,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}
