import 'package:json_annotation/json_annotation.dart';

part 'search_response.g.dart';

@JsonSerializable()
class SearchResponse {
  final int code;
  final String status;
  final SearchData data;

  SearchResponse({
    required this.code,
    required this.status,
    required this.data,
  });

  factory SearchResponse.fromJson(Map<String, dynamic> json) =>
      _$SearchResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SearchResponseToJson(this);
}

@JsonSerializable()
class SearchData {
  final String keyword;
  final String normalizedKeyword;
  final bool isArabic;
  @JsonKey(fromJson: _boolFromJson)
  final bool exactSearch;
  final String searchType;
  final int count;
  final List<SearchAyah> ayahs;
  final List<SearchSurah> surahs;
  final SearchEdition edition;

  static bool _boolFromJson(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return false;
  }

  SearchData({
    required this.keyword,
    required this.normalizedKeyword,
    required this.isArabic,
    required this.exactSearch,
    required this.searchType,
    required this.count,
    required this.ayahs,
    required this.surahs,
    required this.edition,
  });

  factory SearchData.fromJson(Map<String, dynamic> json) =>
      _$SearchDataFromJson(json);

  Map<String, dynamic> toJson() => _$SearchDataToJson(this);
}

@JsonSerializable()
class SearchAyah {
  final int number;
  final String text;
  final SearchSurah surah;
  final int numberInSurah;
  final int juz;
  final int manzil;
  final int page;
  final int ruku;
  final int hizbQuarter;
  final bool sajda;

  SearchAyah({
    required this.number,
    required this.text,
    required this.surah,
    required this.numberInSurah,
    required this.juz,
    required this.manzil,
    required this.page,
    required this.ruku,
    required this.hizbQuarter,
    required this.sajda,
  });

  factory SearchAyah.fromJson(Map<String, dynamic> json) =>
      _$SearchAyahFromJson(json);

  Map<String, dynamic> toJson() => _$SearchAyahToJson(this);
}

@JsonSerializable()
class SearchSurah {
  final int number;
  final String name;
  final String englishName;
  final String englishNameTranslation;
  final String revelationType;
  final int numberOfAyahs;

  SearchSurah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.englishNameTranslation,
    required this.revelationType,
    required this.numberOfAyahs,
  });

  factory SearchSurah.fromJson(Map<String, dynamic> json) =>
      _$SearchSurahFromJson(json);

  Map<String, dynamic> toJson() => _$SearchSurahToJson(this);
}

@JsonSerializable()
class SearchEdition {
  final String identifier;
  final String language;
  final String name;
  final String englishName;
  final String format;
  final String type;
  final String direction;

  SearchEdition({
    required this.identifier,
    required this.language,
    required this.name,
    required this.englishName,
    required this.format,
    required this.type,
    required this.direction,
  });

  factory SearchEdition.fromJson(Map<String, dynamic> json) =>
      _$SearchEditionFromJson(json);

  Map<String, dynamic> toJson() => _$SearchEditionToJson(this);
}




// {

//     "code": 200,
//     "status": "OK",
//     "data": {
//         "keyword": "المقتسمين",
//         "normalizedKeyword": "المقتسمين",
//         "isArabic": true,
//         "exactSearch": true,
//         "searchType": "exact",
//         "count": 1,
//         "ayahs": [
//             {
//                 "number": 1892,
//                 "text": "كما أنزلنا على المقتسمين",
//                 "surah": {
//                     "number": 15,
//                     "name": "سورة الحجر",
//                     "englishName": "Al-Hijr",
//                     "englishNameTranslation": "The Rock",
//                     "revelationType": "Meccan",
//                     "numberOfAyahs": 99
//                 },
//                 "numberInSurah": 90,
//                 "juz": 14,
//                 "manzil": 3,
//                 "page": 266,
//                 "ruku": 223,
//                 "hizbQuarter": 106,
//                 "sajda": false
//             }
//         ],
//         "surahs": [
//             {
//                 "number": 15,
//                 "name": "سورة الحجر",
//                 "englishName": "Al-Hijr",
//                 "englishNameTranslation": "The Rock",
//                 "revelationType": "Meccan",
//                 "numberOfAyahs": 99
//             }
//         ],
//         "edition": {
//             "identifier": "quran-simple-clean",
//             "language": "ar",
//             "name": "Simple Clean",
//             "englishName": "Simple Clean",
//             "format": "text",
//             "type": "quran",
//             "direction": "rtl"
//         }
//     }

// }