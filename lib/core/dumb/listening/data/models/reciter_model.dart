import 'package:furqan/core/dumb/listening/data/models/moshaf_model.dart';

class ReciterModel {
  final int id;
  final String name;
  final String letter;
  final DateTime date;
  final List<MoshafModel> moshafList;

  ReciterModel({
    required this.id,
    required this.name,
    required this.letter,
    required this.date,
    required this.moshafList,
  });

  int get recitationsCount => moshafList.length;

  factory ReciterModel.fromJson(Map<String, dynamic> json) {
    return ReciterModel(
      id: json['id'],
      name: json['name'],
      letter: json['letter'],
      date: DateTime.parse(json['date']),
      moshafList: (json['moshaf'] as List)
          .map((e) => MoshafModel.fromJson(e))
          .toList(),
    );
  }
}

String _formatSurahNumber(int surahNumber) {
  return surahNumber.toString().padLeft(3, '0');
}
