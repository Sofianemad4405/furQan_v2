import 'package:furqan/core/dumb/reading/data/models/verse_model.dart';

class SurahModel {
  final String index;
  final String name;
  final List<VerseModel> verses;
  final int count;
  final List<int> likedAyahs;

  SurahModel({
    required this.index,
    required this.name,
    required this.verses,
    required this.count,
    required this.likedAyahs,
  });

  factory SurahModel.fromJson(
    Map<String, dynamic> json, {
    required List<int> likedAyahs,
    Map<String, dynamic>? translationJson,
  }) {
    final Map<String, dynamic> verseMap = Map<String, dynamic>.from(
      json['verse'],
    );

    final Map<String, dynamic> translationMap =
        translationJson != null && translationJson.containsKey('verse')
        ? Map<String, dynamic>.from(translationJson['verse'])
        : {};

    final verses = verseMap.entries.map((entry) {
      // "verse_1" → 1
      final verseNumber = int.parse(entry.key.replaceAll('verse_', ''));
      final translation = translationMap[entry.key] ?? '';

      return VerseModel(
        verseNumber: verseNumber,
        text: entry.value,
        translation: translation,
        isLiked: likedAyahs.contains(verseNumber),
      );
    }).toList();

    // Sort by verse number (FIXED - was using indexOf which breaks on large lists)
    verses.sort((a, b) => a.verseNumber.compareTo(b.verseNumber));

    return SurahModel(
      index: json['index'],
      name: json['name'],
      verses: verses,
      count: json['count'],
      likedAyahs: likedAyahs,
    );
  }
}
