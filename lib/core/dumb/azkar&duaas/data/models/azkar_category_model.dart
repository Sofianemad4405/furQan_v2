import 'package:furqan/core/dumb/azkar&duaas/domain/entities/azkar_category_entity.dart';

/// Model representing an Azkar category from JSON
class AzkarCategoryModel extends AzkarCategoryEntity {
  const AzkarCategoryModel({
    required super.id,
    required super.title,
    required super.audioUrl,
    required super.textUrl,
  });

  factory AzkarCategoryModel.fromJson(Map<String, dynamic> json) {
    return AzkarCategoryModel(
      id: json['ID'] as int,
      title: json['TITLE'] as String,
      audioUrl: json['AUDIO_URL'] as String,
      textUrl: json['TEXT'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'ID': id, 'TITLE': title, 'AUDIO_URL': audioUrl, 'TEXT': textUrl};
  }

  AzkarCategoryEntity toEntity() {
    return AzkarCategoryEntity(
      id: id,
      title: title,
      audioUrl: audioUrl,
      textUrl: textUrl,
    );
  }
}
