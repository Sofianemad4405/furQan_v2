import 'package:furqan/core/dumb/listening/domain/entities/moshaf.dart';

class MoshafModel extends Moshaf {
  const MoshafModel({
    required super.id,
    required super.name,
    required super.nameAr,
    required super.server,
    required super.surahTotal,
    required super.moshafType,
    required super.availableSurahs,
  });

  /// Create from English JSON only (fallback - uses English name for both)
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
      nameAr: json['name'], // Fallback to English name
      server: json['server'],
      surahTotal: json['surah_total'],
      moshafType: json['moshaf_type'],
      availableSurahs: parsedSurahs,
    );
  }

  /// Create from combined English and Arabic JSON
  factory MoshafModel.fromCombinedJson({
    required Map<String, dynamic> enJson,
    required Map<String, dynamic> arJson,
  }) {
    final rawSurahList = enJson['surah_list'] as String;

    final parsedSurahs = rawSurahList
        .split(',')
        .map((e) => e.trim())
        .map((e) => int.parse(e))
        .map((e) => e.toString().padLeft(3, '0'))
        .toList();

    return MoshafModel(
      id: enJson['id'],
      name: enJson['name'],
      nameAr: arJson['name'] ?? enJson['name'],
      server: enJson['server'],
      surahTotal: enJson['surah_total'],
      moshafType: enJson['moshaf_type'],
      availableSurahs: parsedSurahs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameAr': nameAr,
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
      nameAr: nameAr,
      server: server,
      surahTotal: surahTotal,
      moshafType: moshafType,
      availableSurahs: availableSurahs,
    );
  }
}
