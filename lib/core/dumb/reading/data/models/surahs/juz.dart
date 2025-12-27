class JuzInfo {
  final int index;
  final int startVerse;
  final int endVerse;

  JuzInfo({
    required this.index,
    required this.startVerse,
    required this.endVerse,
  });

  factory JuzInfo.fromJson(Map<String, dynamic> json) {
    return JuzInfo(
      index: int.parse(json['index']),
      startVerse: int.parse(json['verse']['start'].replaceAll('verse_', '')),
      endVerse: int.parse(json['verse']['end'].replaceAll('verse_', '')),
    );
  }
}
