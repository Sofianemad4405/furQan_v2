import 'package:equatable/equatable.dart';

class TafsirAudio extends Equatable {
  final int id;
  final int tafsirId;
  final String name;
  final String? nameEn;
  final String url;
  final int suraId;

  const TafsirAudio({
    required this.id,
    required this.tafsirId,
    required this.name,
    this.nameEn,
    required this.url,
    required this.suraId,
  });

  factory TafsirAudio.fromJson(Map<String, dynamic> json) {
    return TafsirAudio(
      id: json['id'] as int,
      tafsirId: json['tafsir_id'] as int,
      name: json['name'] as String,
      nameEn: json['nameEn'] as String?,
      url: json['url'] as String,
      suraId: json['sura_id'] as int,
    );
  }

  @override
  List<Object?> get props => [id, tafsirId, name, url, suraId];
}

class TafsirCollection extends Equatable {
  final String name;
  final List<TafsirAudio> audios;

  const TafsirCollection({required this.name, required this.audios});

  factory TafsirCollection.fromJson(Map<String, dynamic> json) {
    return TafsirCollection(
      name: json['name'] as String,
      audios: (json['soar'] as List<dynamic>)
          .map((e) => TafsirAudio.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [name, audios];
}

class GroupedSurahTafsir extends Equatable {
  final int suraId;
  final String suraName;
  final String suraNameArabic;
  final List<TafsirAudio> audios;
  final int count;

  const GroupedSurahTafsir({
    required this.suraId,
    required this.suraName,
    required this.suraNameArabic,
    required this.audios,
    required this.count,
  });

  @override
  List<Object?> get props => [suraId, suraName, suraNameArabic, audios, count];
}
