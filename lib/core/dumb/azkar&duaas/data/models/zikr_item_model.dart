import 'package:furqan/core/dumb/azkar&duaas/domain/entities/zikr_item_entity.dart';

/// Model representing a single Zikr item from JSON (API response)
class ZikrItemModel extends ZikrItemEntity {
  const ZikrItemModel({
    required super.id,
    required super.arabicText,
    required super.translatedText,
    required super.languageArabicTranslatedText,
    required super.repeatCount,
    required super.audioUrl,
  });

  factory ZikrItemModel.fromJson(Map<String, dynamic> json) {
    return ZikrItemModel(
      id: json['ID'] as int,
      arabicText: json['ARABIC_TEXT'] as String? ?? '',
      translatedText: json['TRANSLATED_TEXT'] as String? ?? '',
      languageArabicTranslatedText:
          json['LANGUAGE_ARABIC_TRANSLATED_TEXT'] as String? ?? '',
      repeatCount: json['REPEAT'] as int? ?? 1,
      audioUrl: json['AUDIO'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'ARABIC_TEXT': arabicText,
      'TRANSLATED_TEXT': translatedText,
      'LANGUAGE_ARABIC_TRANSLATED_TEXT': languageArabicTranslatedText,
      'REPEAT': repeatCount,
      'AUDIO': audioUrl,
    };
  }

  ZikrItemEntity toEntity() {
    return ZikrItemEntity(
      id: id,
      arabicText: arabicText,
      translatedText: translatedText,
      languageArabicTranslatedText: languageArabicTranslatedText,
      repeatCount: repeatCount,
      audioUrl: audioUrl,
    );
  }
}
