import 'package:furqan/core/dumb/reading/data/models/reciters&audio/moshaf_model.dart';

class ReciterModel {
  final int id;
  final String name;
  final String nameAr;
  final String letter;
  final DateTime date;
  final List<MoshafModel> moshafs;

  ReciterModel({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.letter,
    required this.date,
    required this.moshafs,
  });

  factory ReciterModel.fromJson(Map<String, dynamic> json) {
    return ReciterModel(
      id: json['id'],
      name: json['name'],
      nameAr: json['nameAr'],
      letter: json['letter'],
      date: DateTime.parse(json['date']),
      moshafs: (json['moshaf'] as List)
          .map((e) => MoshafModel.fromJson(e))
          .toList(),
    );
  }

  /// عدد الروايات
  int get riwayatCount => moshafs.length;

  /// هل الشيخ عنده سورة معينة في أي مصحف
  bool hasSurah(int surahNumber) {
    for (final moshaf in moshafs) {
      if (moshaf.hasSurah(surahNumber)) {
        return true;
      }
    }
    return false;
  }

  /// Map<اسم الرواية, هل المصحف كامل>
  Map<String, bool> get riwayatCompletionMap {
    final Map<String, bool> result = {};
    for (final moshaf in moshafs) {
      result[moshaf.name] = moshaf.isComplete;
    }
    return result;
  }

  /// هل عنده أي مصحف كامل
  bool get hasAnyCompleteMoshaf {
    for (final moshaf in moshafs) {
      if (moshaf.isComplete) return true;
    }
    return false;
  }

  /// يرجّع أول مصحف يحتوي على السورة (للتشغيل)
  MoshafModel? getPlayableMoshaf(int surahNumber) {
    for (final moshaf in moshafs) {
      if (moshaf.hasSurah(surahNumber)) {
        return moshaf;
      }
    }
    return null;
  }
}
