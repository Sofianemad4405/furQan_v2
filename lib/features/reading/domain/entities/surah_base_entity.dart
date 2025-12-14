import 'package:hive/hive.dart';

part 'surah_base_entity.g.dart';

@HiveType(typeId: 0)
class SurahBaseEntity extends HiveObject {
  @HiveField(0)
  final String surahName;
  @HiveField(1)
  final String surahNameArabic;
  @HiveField(2)
  final String surahNameArabicLong;
  @HiveField(3)
  final String surahNameTranslation;
  @HiveField(4)
  final String revelationPlace;
  @HiveField(5)
  final int totalAyah;
  SurahBaseEntity({
    required this.surahName,
    required this.surahNameArabic,
    required this.surahNameArabicLong,
    required this.surahNameTranslation,
    required this.revelationPlace,
    required this.totalAyah,
  });
}
