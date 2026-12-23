class WarshAyah {
  final int numberInSurah;
  final String text;

  const WarshAyah({required this.numberInSurah, required this.text});

  Map<String, dynamic> toJson() => {
    'numberInSurah': numberInSurah,
    'text': text,
  };

  factory WarshAyah.fromJson(Map<String, dynamic> json) {
    return WarshAyah(
      numberInSurah: (json['numberInSurah'] as num).toInt(),
      text: json['text'] as String? ?? '',
    );
  }
}
