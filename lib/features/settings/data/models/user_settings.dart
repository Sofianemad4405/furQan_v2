import 'package:equatable/equatable.dart';

/// Model for user settings stored in Supabase
class UserSettings extends Equatable {
  final String userId;
  final bool? autoPlay;
  final bool? notificationsPrayer;
  final bool? notificationsReading;
  final bool? notificationsChallenges;
  final String? fontSize;
  final String? defaultReciterId;
  final String? translationLanguage; // Locale code (e.g., 'en', 'ar')
  final bool? showTranslation;

  const UserSettings({
    required this.userId,
    this.autoPlay,
    this.notificationsPrayer,
    this.notificationsReading,
    this.notificationsChallenges,
    this.fontSize,
    this.defaultReciterId,
    this.translationLanguage,
    this.showTranslation,
  });

  /// Create from Supabase JSON
  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      userId: json['user_id'] as String,
      autoPlay: json['auto_play'] as bool?,
      notificationsPrayer: json['notifications_prayer'] as bool?,
      notificationsReading: json['notifications_reading'] as bool?,
      notificationsChallenges: json['notifications_challenges'] as bool?,
      fontSize: json['font_size'] as String?,
      defaultReciterId: json['default_reciter_id'] as String?,
      translationLanguage: json['translation_language'] as String?,
      showTranslation: json['show_translation'] as bool?,
    );
  }

  /// Convert to Supabase JSON
  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'auto_play': autoPlay,
      'notifications_prayer': notificationsPrayer,
      'notifications_reading': notificationsReading,
      'notifications_challenges': notificationsChallenges,
      'font_size': fontSize,
      'default_reciter_id': defaultReciterId,
      'translation_language': translationLanguage,
      'show_translation': showTranslation,
    };
  }

  UserSettings copyWith({
    String? userId,
    bool? autoPlay,
    bool? notificationsPrayer,
    bool? notificationsReading,
    bool? notificationsChallenges,
    String? fontSize,
    String? defaultReciterId,
    String? translationLanguage,
    bool? showTranslation,
  }) {
    return UserSettings(
      userId: userId ?? this.userId,
      autoPlay: autoPlay ?? this.autoPlay,
      notificationsPrayer: notificationsPrayer ?? this.notificationsPrayer,
      notificationsReading: notificationsReading ?? this.notificationsReading,
      notificationsChallenges:
          notificationsChallenges ?? this.notificationsChallenges,
      fontSize: fontSize ?? this.fontSize,
      defaultReciterId: defaultReciterId ?? this.defaultReciterId,
      translationLanguage: translationLanguage ?? this.translationLanguage,
      showTranslation: showTranslation ?? this.showTranslation,
    );
  }

  @override
  List<Object?> get props => [
    userId,
    autoPlay,
    notificationsPrayer,
    notificationsReading,
    notificationsChallenges,
    fontSize,
    defaultReciterId,
    translationLanguage,
    showTranslation,
  ];
}
