class SimilarAyahModel {
  final String verseKey;
  final String matchedAyahKey;
  final int matchedWordsCount;
  final int coverage;
  final int score;
  final String matchWordsRange;

  SimilarAyahModel({
    required this.verseKey,
    required this.matchedAyahKey,
    required this.matchedWordsCount,
    required this.coverage,
    required this.score,
    required this.matchWordsRange,
  });

  factory SimilarAyahModel.fromMap(Map<String, dynamic> map) {
    return SimilarAyahModel(
      verseKey: map['verse_key'] as String,
      matchedAyahKey: map['matched_ayah_key'] as String,
      matchedWordsCount: map['matched_words_count'] as int,
      coverage: map['coverage'] as int,
      score: map['score'] as int,
      matchWordsRange: map['match_words_range'] as String,
    );
  }
}
