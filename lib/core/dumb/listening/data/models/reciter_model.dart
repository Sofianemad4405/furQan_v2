import 'package:furqan/core/dumb/listening/data/models/moshaf_model.dart';
import 'package:furqan/core/dumb/listening/domain/entities/reciter.dart';

class ReciterModel extends Reciter {
  const ReciterModel({
    required super.id,
    required super.name,
    required super.nameAr,
    required super.letter,
    required super.letterAr,
    required super.date,
    required super.moshafList,
  });

  /// Create from English JSON
  factory ReciterModel.fromEnJson(Map<String, dynamic> json) {
    return ReciterModel(
      id: json['id'],
      name: json['name'],
      nameAr: '', // Will be filled from Arabic JSON
      letter: json['letter'],
      letterAr: '', // Will be filled from Arabic JSON
      date: DateTime.parse(json['date']),
      moshafList: (json['moshaf'] as List)
          .map((e) => MoshafModel.fromJson(e))
          .toList(),
    );
  }

  /// Create from Arabic JSON
  factory ReciterModel.fromArJson(Map<String, dynamic> json) {
    return ReciterModel(
      id: json['id'],
      name: '', // Will be filled from English JSON
      nameAr: json['name'],
      letter: '', // Will be filled from English JSON
      letterAr: json['letter'],
      date: DateTime.parse(json['date']),
      moshafList: (json['moshaf'] as List)
          .map((e) => MoshafModel.fromJson(e))
          .toList(),
    );
  }

  /// Create combined from both English and Arabic JSONs
  factory ReciterModel.fromCombinedJson({
    required Map<String, dynamic> enJson,
    required Map<String, dynamic> arJson,
  }) {
    // Build combined moshaf list with localized names
    final enMoshafList = (enJson['moshaf'] as List)
        .cast<Map<String, dynamic>>();
    final arMoshafList = (arJson['moshaf'] as List)
        .cast<Map<String, dynamic>>();

    // Create a map of Arabic moshaf by ID for quick lookup
    final arMoshafMap = <int, Map<String, dynamic>>{};
    for (final ar in arMoshafList) {
      arMoshafMap[ar['id']] = ar;
    }

    // Combine moshaf data
    final combinedMoshafList = <MoshafModel>[];
    for (final en in enMoshafList) {
      final id = en['id'];
      final ar = arMoshafMap[id];
      if (ar != null) {
        combinedMoshafList.add(
          MoshafModel.fromCombinedJson(enJson: en, arJson: ar),
        );
      } else {
        combinedMoshafList.add(MoshafModel.fromJson(en));
      }
    }

    return ReciterModel(
      id: enJson['id'],
      name: enJson['name'],
      nameAr: arJson['name'],
      letter: enJson['letter'],
      letterAr: arJson['letter'],
      date: DateTime.parse(enJson['date']),
      moshafList: combinedMoshafList,
    );
  }

  /// Create with only English data (when Arabic not available)
  factory ReciterModel.fromEnJsonOnly(Map<String, dynamic> json) {
    return ReciterModel(
      id: json['id'],
      name: json['name'],
      nameAr: json['name'], // Fallback to English name
      letter: json['letter'],
      letterAr: json['letter'], // Fallback to English letter
      date: DateTime.parse(json['date']),
      moshafList: (json['moshaf'] as List)
          .map((e) => MoshafModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameAr': nameAr,
      'letter': letter,
      'letterAr': letterAr,
      'date': date.toIso8601String(),
      'moshaf': moshafList.map((e) => (e as MoshafModel).toJson()).toList(),
    };
  }

  /// Create a copy with Arabic name
  ReciterModel copyWithArabicName(String arabicName) {
    return ReciterModel(
      id: id,
      name: name,
      nameAr: arabicName,
      letter: letter,
      letterAr: letterAr,
      date: date,
      moshafList: moshafList,
    );
  }

  /// Convert to domain entity
  Reciter toEntity() {
    return Reciter(
      id: id,
      name: name,
      nameAr: nameAr,
      letter: letter,
      letterAr: letterAr,
      date: date,
      moshafList: moshafList,
    );
  }
}
