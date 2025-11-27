import 'package:json_annotation/json_annotation.dart';

part 'user_settings.g.dart';

@JsonSerializable()
class UserSettings {
  @JsonKey(name: 'user_id')
  final int userId;

  @JsonKey(name: 'auto_play')
  final bool autoPlay;

  @JsonKey(name: 'notifications_prayer')
  final bool notificationsPrayer;

  @JsonKey(name: 'notifications_reading')
  final bool notificationsReading;

  @JsonKey(name: 'notifications_challenges')
  final bool notificationsChallenges;

  @JsonKey(name: 'show_translation')
  final bool showTranslation;

  @JsonKey(name: 'font_size')
  final String fontSize;

  @JsonKey(name: 'default_reciter_id')
  final String defaultReciterId;

  @JsonKey(name: 'translation_language')
  final String translationLanguage;

  UserSettings({
    required this.userId,
    this.autoPlay = true,
    this.notificationsPrayer = true,
    this.notificationsReading = true,
    this.notificationsChallenges = false,
    this.fontSize = 'medium',
    this.defaultReciterId = '1',
    this.translationLanguage = 'en',
    this.showTranslation = true,
  });

  factory UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$UserSettingsToJson(this);

  UserSettings copyWith({
    int? userId,
    bool? autoPlay,
    bool? notificationsPrayer,
    bool? notificationsReading,
    bool? notificationsChallenges,
    bool? showTranslation,
    String? fontSize,
    String? defaultReciterId,
    String? translationLanguage,
  }) {
    return UserSettings(
      userId: userId ?? this.userId,
      autoPlay: autoPlay ?? this.autoPlay,
      notificationsPrayer: notificationsPrayer ?? this.notificationsPrayer,
      notificationsReading: notificationsReading ?? this.notificationsReading,
      notificationsChallenges:
          notificationsChallenges ?? this.notificationsChallenges,
      showTranslation: showTranslation ?? this.showTranslation,
      fontSize: fontSize ?? this.fontSize,
      defaultReciterId: defaultReciterId ?? this.defaultReciterId,
      translationLanguage: translationLanguage ?? this.translationLanguage,
    );
  }
}
