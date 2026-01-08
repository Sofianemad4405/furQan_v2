import 'package:furqan/core/dumb/azkar&duaas/data/models/zikr_item_model.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/entities/azkar_category_entity.dart';

/// Model representing an Azkar category from JSON
class AzkarCategoryModel extends AzkarCategoryEntity {
  const AzkarCategoryModel({
    required super.id,
    required super.title,
    required super.audioUrl,
    required super.textUrl,
    super.azkar,
  });

  factory AzkarCategoryModel.fromJson(Map<String, dynamic> json) {
    return AzkarCategoryModel(
      id: json['ID'] as int,
      title: json['TITLE'] as String,
      audioUrl: json['AUDIO_URL'] as String,
      textUrl: json['TEXT'] as String,
      azkar: json['AZKAR'] != null
          ? (json['AZKAR'] as List)
                .map((i) => ZikrItemModel.fromJson(i as Map<String, dynamic>))
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'TITLE': title,
      'AUDIO_URL': audioUrl,
      'TEXT': textUrl,
      if (azkar != null)
        'AZKAR': azkar!
            .map(
              (a) => ZikrItemModel(
                id: a.id,
                arabicText: a.arabicText,
                translatedText: a.translatedText,
                languageArabicTranslatedText: a.languageArabicTranslatedText,
                repeatCount: a.repeatCount,
                audioUrl: a.audioUrl,
              ).toJson(),
            )
            .toList(),
    };
  }

  AzkarCategoryEntity toEntity() {
    return AzkarCategoryEntity(
      id: id,
      title: title,
      audioUrl: audioUrl,
      textUrl: textUrl,
      azkar: azkar,
    );
  }
}
