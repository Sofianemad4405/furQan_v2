import 'package:furqan/core/dumb/reading/domain/entities/verse.dart';

class VerseModel {
  final int verseNumber;
  final String text; // Arabic text
  final String translation; // English translation
  final bool isLiked;

  VerseModel({
    required this.verseNumber,
    required this.text,
    required this.translation,
    required this.isLiked,
  });

  VerseModel copyWith({
    int? verseNumber,
    String? text,
    String? translation,
    bool? isLiked,
  }) {
    return VerseModel(
      verseNumber: verseNumber ?? this.verseNumber,
      text: text ?? this.text,
      translation: translation ?? this.translation,
      isLiked: isLiked ?? this.isLiked,
    );
  }

  Verse toVerse() => Verse(
    verseNumber: verseNumber,
    text: text,
    translation: translation,
    isLiked: isLiked,
  );
}
