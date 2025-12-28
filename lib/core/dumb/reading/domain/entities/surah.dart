import 'verse.dart';

class Surah {
  final String index;
  final String name;
  final List<Verse> verses;
  final int count;

  Surah({
    required this.index,
    required this.name,
    required this.verses,
    required this.count,
  });

  // Surah copyWith({
  //   String? index,
  //   String? name,
  //   List<Verse>? verses,
  //   int? count,
  // }) {
  //   return Surah(
  //     index: index ?? this.index,
  //     name: name ?? this.name,
  //     verses: verses ?? this.verses,
  //     count: count ?? this.count,
  //   );
  // }
}
