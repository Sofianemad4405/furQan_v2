// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchResponse _$SearchResponseFromJson(Map<String, dynamic> json) =>
    SearchResponse(
      code: (json['code'] as num).toInt(),
      status: json['status'] as String,
      data: SearchData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SearchResponseToJson(SearchResponse instance) =>
    <String, dynamic>{
      'code': instance.code,
      'status': instance.status,
      'data': instance.data,
    };

SearchData _$SearchDataFromJson(Map<String, dynamic> json) => SearchData(
      keyword: json['keyword'] as String,
      normalizedKeyword: json['normalizedKeyword'] as String,
      isArabic: json['isArabic'] as bool,
      exactSearch: SearchData._boolFromJson(json['exactSearch']),
      searchType: json['searchType'] as String,
      count: (json['count'] as num).toInt(),
      ayahs: (json['ayahs'] as List<dynamic>)
          .map((e) => SearchAyah.fromJson(e as Map<String, dynamic>))
          .toList(),
      surahs: (json['surahs'] as List<dynamic>)
          .map((e) => SearchSurah.fromJson(e as Map<String, dynamic>))
          .toList(),
      edition: SearchEdition.fromJson(json['edition'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SearchDataToJson(SearchData instance) =>
    <String, dynamic>{
      'keyword': instance.keyword,
      'normalizedKeyword': instance.normalizedKeyword,
      'isArabic': instance.isArabic,
      'exactSearch': instance.exactSearch,
      'searchType': instance.searchType,
      'count': instance.count,
      'ayahs': instance.ayahs,
      'surahs': instance.surahs,
      'edition': instance.edition,
    };

SearchAyah _$SearchAyahFromJson(Map<String, dynamic> json) => SearchAyah(
      number: (json['number'] as num).toInt(),
      text: json['text'] as String,
      surah: SearchSurah.fromJson(json['surah'] as Map<String, dynamic>),
      numberInSurah: (json['numberInSurah'] as num).toInt(),
      juz: (json['juz'] as num).toInt(),
      manzil: (json['manzil'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      ruku: (json['ruku'] as num).toInt(),
      hizbQuarter: (json['hizbQuarter'] as num).toInt(),
      sajda: json['sajda'] as bool,
    );

Map<String, dynamic> _$SearchAyahToJson(SearchAyah instance) =>
    <String, dynamic>{
      'number': instance.number,
      'text': instance.text,
      'surah': instance.surah,
      'numberInSurah': instance.numberInSurah,
      'juz': instance.juz,
      'manzil': instance.manzil,
      'page': instance.page,
      'ruku': instance.ruku,
      'hizbQuarter': instance.hizbQuarter,
      'sajda': instance.sajda,
    };

SearchSurah _$SearchSurahFromJson(Map<String, dynamic> json) => SearchSurah(
      number: (json['number'] as num).toInt(),
      name: json['name'] as String,
      englishName: json['englishName'] as String,
      englishNameTranslation: json['englishNameTranslation'] as String,
      revelationType: json['revelationType'] as String,
      numberOfAyahs: (json['numberOfAyahs'] as num).toInt(),
    );

Map<String, dynamic> _$SearchSurahToJson(SearchSurah instance) =>
    <String, dynamic>{
      'number': instance.number,
      'name': instance.name,
      'englishName': instance.englishName,
      'englishNameTranslation': instance.englishNameTranslation,
      'revelationType': instance.revelationType,
      'numberOfAyahs': instance.numberOfAyahs,
    };

SearchEdition _$SearchEditionFromJson(Map<String, dynamic> json) =>
    SearchEdition(
      identifier: json['identifier'] as String,
      language: json['language'] as String,
      name: json['name'] as String,
      englishName: json['englishName'] as String,
      format: json['format'] as String,
      type: json['type'] as String,
      direction: json['direction'] as String,
    );

Map<String, dynamic> _$SearchEditionToJson(SearchEdition instance) =>
    <String, dynamic>{
      'identifier': instance.identifier,
      'language': instance.language,
      'name': instance.name,
      'englishName': instance.englishName,
      'format': instance.format,
      'type': instance.type,
      'direction': instance.direction,
    };
