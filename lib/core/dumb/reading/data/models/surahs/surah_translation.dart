class SurahTranslation {
  final String index;
  final String name;
  final Map<String, String> verses;
  final int count;

  SurahTranslation({
    required this.index,
    required this.name,
    required this.verses,
    required this.count,
  });

  factory SurahTranslation.fromJson(Map<String, dynamic> json) {
    return SurahTranslation(
      index: json['index'],
      name: json['name'],
      verses: Map<String, String>.from(json['verse']),
      count: json['count'],
    );
  }
}
