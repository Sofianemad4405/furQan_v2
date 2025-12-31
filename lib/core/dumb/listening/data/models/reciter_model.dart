import 'package:furqan/core/dumb/listening/data/models/moshaf_model.dart';
import 'package:furqan/core/dumb/listening/domain/entities/reciter.dart';

class ReciterModel extends Reciter {
  const ReciterModel({
    required super.id,
    required super.name,
    required super.nameAr,
    required super.letter,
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
      letter: json['letter'],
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
    return ReciterModel(
      id: enJson['id'],
      name: enJson['name'],
      nameAr: arJson['name'],
      letter: enJson['letter'],
      date: DateTime.parse(enJson['date']),
      moshafList: (enJson['moshaf'] as List)
          .map((e) => MoshafModel.fromJson(e))
          .toList(),
    );
  }

  /// Create with only English data (when Arabic not available)
  factory ReciterModel.fromEnJsonOnly(Map<String, dynamic> json) {
    return ReciterModel(
      id: json['id'],
      name: json['name'],
      nameAr: json['name'], // Fallback to English name
      letter: json['letter'],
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
      date: date,
      moshafList: moshafList,
    );
  }
}
