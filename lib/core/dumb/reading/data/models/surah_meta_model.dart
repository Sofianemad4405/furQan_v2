// {
//     "place": "Mecca",
//     "type": "Makkiyah",
//     "count": 21,
//     "title": "Al-Lail",
//     "titleAr": "الليل",
//     "titleEn": "The Night",
//     "index": "092",
//     "pages": "560",
//     "juz": [
//       {
//         "index": "30",
//         "verse": {
//           "start": "verse_1",
//           "end": "verse_21"
//         }
//       }
//     ]
//   },
class SurahMetaModel {
  final String place;
  final String type;
  final int count;
  final String title;
  final String titleAr;
  final String titleEn;
  final String index;

  SurahMetaModel({
    required this.place,
    required this.type,
    required this.count,
    required this.title,
    required this.titleAr,
    required this.titleEn,
    required this.index,
  });

  factory SurahMetaModel.fromJson(Map<String, dynamic> json) {
    return SurahMetaModel(
      place: json['place'],
      type: json['type'],
      count: json['count'],
      title: json['title'],
      titleAr: json['titleAr'],
      titleEn: json['titleEn'],
      index: json['index'],
    );
  }
}
