import 'package:furqan/core/dumb/reading/data/models/surahs/juz.dart';

class SurahMeta {
  final int index;
  final String title;
  final String titleAr;
  final String titleEn;
  final String place;
  final String type;
  final int ayahCount;
  final List<JuzInfo> juz;

  const SurahMeta({
    required this.index,
    required this.title,
    required this.titleAr,
    required this.place,
    required this.type,
    required this.ayahCount,
    required this.juz,
    required this.titleEn,
  });

  factory SurahMeta.fromJson(Map<String, dynamic> json) {
    return SurahMeta(
      index: int.parse(json['index']),
      title: json['title'],
      titleAr: json['titleAr'],
      place: json['place'],
      type: json['type'],
      ayahCount: json['count'],
      juz: (json['juz'] as List).map((e) => JuzInfo.fromJson(e)).toList(),
      titleEn: json['titleEn'],
    );
  }
}
