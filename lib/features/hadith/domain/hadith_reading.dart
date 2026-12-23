/// Structured short explanation / verification entry parsed from Dorar.net.
class HadithExplanation {
  final String text;
  final String? narrator;
  final String? muhaddith;
  final String? source;
  final String? ruling;
  final String? summary;

  const HadithExplanation({
    required this.text,
    this.narrator,
    this.muhaddith,
    this.source,
    this.ruling,
    this.summary,
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'narrator': narrator,
    'muhaddith': muhaddith,
    'source': source,
    'ruling': ruling,
    'summary': summary,
  };

  factory HadithExplanation.fromJson(Map<String, dynamic> json) {
    return HadithExplanation(
      text: json['text'] as String? ?? '',
      narrator: json['narrator'] as String?,
      muhaddith: json['muhaddith'] as String?,
      source: json['source'] as String?,
      ruling: json['ruling'] as String?,
      summary: json['summary'] as String?,
    );
  }
}

abstract interface class HadithReading {
  static const defaultFontSize = 22.0;
  static const minFontSize = 16.0;
  static const maxFontSize = 32.0;
  Future<double> loadFontSize();
  Future<double> saveFontSize(double size);
  Future<HadithExplanation?> fetchExplanation({
    required int bookId,
    required int hadithId,
    required String arabicText,
  });
}
