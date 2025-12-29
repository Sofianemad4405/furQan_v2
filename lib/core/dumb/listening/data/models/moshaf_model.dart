class MoshafModel {
  final int id;
  final String name;
  final String server;
  final int surahTotal;
  final int moshafType;

  /// Stored as formatted strings: ["001", "002", "114"]
  final List<String> availableSurahs;

  MoshafModel({
    required this.id,
    required this.name,
    required this.server,
    required this.surahTotal,
    required this.moshafType,
    required this.availableSurahs,
  });

  factory MoshafModel.fromJson(Map<String, dynamic> json) {
    final rawSurahList = json['surah_list'] as String;

    final parsedSurahs = rawSurahList
        .split(',')
        .map((e) => e.trim())
        .map((e) => int.parse(e))
        .map((e) => e.toString().padLeft(3, '0'))
        .toList();

    return MoshafModel(
      id: json['id'],
      name: json['name'],
      server: json['server'],
      surahTotal: json['surah_total'],
      moshafType: json['moshaf_type'],
      availableSurahs: parsedSurahs,
    );
  }

  // =============================
  // Business Logic (المهم)
  // =============================

  /// هل السورة موجودة في القراءة دي؟
  bool hasSurah(int surahNumber) {
    final formatted = surahNumber.toString().padLeft(3, '0');
    return availableSurahs.contains(formatted);
  }

  /// يرجع لينك mp3 للسورة
  /// throws Exception لو السورة مش موجودة
  String getSurahAudioUrl(int surahNumber) {
    if (!hasSurah(surahNumber)) {
      throw Exception('Surah $surahNumber is not available in this recitation');
    }

    final formatted = surahNumber.toString().padLeft(3, '0');
    return '$server$formatted.mp3';
  }
}
