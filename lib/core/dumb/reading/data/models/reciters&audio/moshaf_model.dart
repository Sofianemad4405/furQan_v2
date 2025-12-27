class MoshafModel {
  final int id;
  final String name;
  final String server;
  final int surahTotal;
  final int moshafType;
  final List<int> surahList;

  MoshafModel({
    required this.id,
    required this.name,
    required this.server,
    required this.surahTotal,
    required this.moshafType,
    required this.surahList,
  });

  factory MoshafModel.fromJson(Map<String, dynamic> json) {
    return MoshafModel(
      id: json['id'],
      name: json['name'],
      server: json['server'],
      surahTotal: json['surah_total'],
      moshafType: json['moshaf_type'],
      surahList: _parseSurahList(json['surah_list']),
    );
  }

  static List<int> _parseSurahList(String value) {
    return value.split(',').map((e) => int.parse(e.trim())).toList();
  }

  /// هل المصحف كامل (114 سورة)
  bool get isComplete => surahList.length == 114;

  /// هل المصحف يحتوي على سورة معينة
  bool hasSurah(int surahNumber) {
    return surahList.contains(surahNumber);
  }

  String? getSurahAudioUrl(int surahNumber) {
    if (!hasSurah(surahNumber)) {
      return null;
    }

    final String formattedSurah = surahNumber.toString().padLeft(3, '0');

    return '$server$formattedSurah.mp3';
  }
}
