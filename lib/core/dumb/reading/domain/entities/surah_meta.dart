class SurahMeta {
  final String place;
  final String type;
  final int count;
  final String title;
  final String titleAr;
  final String titleEn;
  final String index;
  SurahMeta({
    required this.index,
    required this.count,
    required this.place,
    required this.type,
    required this.title,
    required this.titleAr,
    required this.titleEn,
  });

  factory SurahMeta.fromJson(Map<String, dynamic> json) => SurahMeta(
    index: json["index"],
    count: json["count"],
    place: json["place"],
    type: json["type"],
    title: json["title"],
    titleAr: json["titleAr"],
    titleEn: json["titleEn"],
  );
}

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
