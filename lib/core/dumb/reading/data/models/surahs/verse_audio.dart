class VerseAudio {
  final String file;
  final int size;
  final String unit;

  VerseAudio({required this.file, required this.size, required this.unit});

  factory VerseAudio.fromJson(Map<String, dynamic> json) {
    return VerseAudio(
      file: json['file'],
      size: json['size'],
      unit: json['unit'],
    );
  }
}

class SurahAudio {
  final String index;
  final Map<String, VerseAudio> verses;
  final int count;

  SurahAudio({required this.index, required this.verses, required this.count});

  factory SurahAudio.fromJson(Map<String, dynamic> json) {
    final rawVerses = json['verse'] as Map<String, dynamic>;

    return SurahAudio(
      index: json['index'],
      verses: rawVerses.map((k, v) => MapEntry(k, VerseAudio.fromJson(v))),
      count: json['count'],
    );
  }
}
