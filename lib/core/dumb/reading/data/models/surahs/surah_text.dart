class SurahText {
  final String index;
  final String name;
  final Map<String, String> verses;
  final int count;

  SurahText({
    required this.index,
    required this.name,
    required this.verses,
    required this.count,
  });

  factory SurahText.fromJson(Map<String, dynamic> json) {
    return SurahText(
      index: json['index'],
      name: json['name'],
      verses: Map<String, String>.from(json['verse']),
      count: json['count'],
    );
  }
}
