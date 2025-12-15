import 'package:furqan/core/entities/audio_entity.dart';
import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class SurahEntity extends HiveObject {
  @HiveField(0)
  final int surahNo;
  @HiveField(1)
  final String surahName;
  @HiveField(2)
  final String surahNameArabic;
  @HiveField(3)
  final String surahNameArabicLong;
  @HiveField(4)
  final String surahNameTranslation;
  @HiveField(5)
  final String revelationPlace;
  @HiveField(6)
  final int totalAyah;
  @HiveField(7)
  final Map<String, AudioEntity> surahAudio;
  @HiveField(8)
  final List<String>? english;
  @HiveField(9)
  final List<String>? arabic1;
  @HiveField(10)
  final List<String>? arabic2;
  @HiveField(11)
  final List<String>? bengali;
  @HiveField(12)
  final List<String>? urdu;
  @HiveField(13)
  final List<String>? turkish;
  @HiveField(14)
  final List<String>? uzbek;

  SurahEntity({
    required this.surahNo,
    required this.surahName,
    required this.surahNameArabic,
    required this.surahNameArabicLong,
    required this.surahNameTranslation,
    required this.revelationPlace,
    required this.totalAyah,
    required this.surahAudio,
    required this.english,
    required this.arabic1,
    required this.arabic2,
    required this.bengali,
    required this.urdu,
    required this.turkish,
    required this.uzbek,
  });
}
