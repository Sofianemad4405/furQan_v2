import 'package:furqan/core/dumb/listening/domain/entities/moshaf.dart';

class MoshafModel extends Moshaf {
  const MoshafModel({
    required super.id,
    required super.name,
    required super.server,
    required super.surahTotal,
    required super.moshafType,
    required super.availableSurahs,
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'server': server,
      'surah_total': surahTotal,
      'moshaf_type': moshafType,
      'surah_list': availableSurahs
          .map((s) => int.parse(s).toString())
          .join(','),
    };
  }

  /// Convert to domain entity
  Moshaf toEntity() {
    return Moshaf(
      id: id,
      name: name,
      server: server,
      surahTotal: surahTotal,
      moshafType: moshafType,
      availableSurahs: availableSurahs,
    );
  }
}
