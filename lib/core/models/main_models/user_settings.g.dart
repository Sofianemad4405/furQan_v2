// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserSettings _$UserSettingsFromJson(Map<String, dynamic> json) => UserSettings(
      userId: (json['user_id'] as num).toInt(),
      autoPlay: json['auto_play'] as bool? ?? true,
      notificationsPrayer: json['notifications_prayer'] as bool? ?? true,
      notificationsReading: json['notifications_reading'] as bool? ?? true,
      notificationsChallenges:
          json['notifications_challenges'] as bool? ?? false,
      fontSize: json['font_size'] as String? ?? 'medium',
      defaultReciterId: json['default_reciter_id'] as String? ?? '1',
      translationLanguage: json['translation_language'] as String? ?? 'en',
      showTranslation: json['show_translation'] as bool? ?? true,
    );

Map<String, dynamic> _$UserSettingsToJson(UserSettings instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'auto_play': instance.autoPlay,
      'notifications_prayer': instance.notificationsPrayer,
      'notifications_reading': instance.notificationsReading,
      'notifications_challenges': instance.notificationsChallenges,
      'show_translation': instance.showTranslation,
      'font_size': instance.fontSize,
      'default_reciter_id': instance.defaultReciterId,
      'translation_language': instance.translationLanguage,
    };
