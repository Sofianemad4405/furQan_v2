class UserPreferences {
  final bool notificationsEnabled;
  final bool prayerNotifications;
  final bool readingNotifications;
  final bool dailyChallengesNotifications;
  final bool showTranslation;
  final bool showTransliteration;
  final bool autoPlay;
  final String language;
  final String themeMode;
  final String fontSize;
  final String defaultReciterId;
  // final FontSize fontSize;
  // final Language language;
  // final String defaultReciterId;
  // final bool autoPlayNextAyah;
  // final bool showTranslation;
  // final bool prayerRemaindersActivated;
  // final bool readingRemaindersActivated;
  // final bool challengeUpdatedActivated;

  const UserPreferences({
    required this.notificationsEnabled,
    required this.prayerNotifications,
    required this.readingNotifications,
    required this.language,
    required this.themeMode,
    required this.autoPlay,
    required this.showTranslation,
    required this.showTransliteration,
    required this.fontSize,
    required this.defaultReciterId,
    required this.dailyChallengesNotifications,
  });

  factory UserPreferences.initial() {
    return const UserPreferences(
      notificationsEnabled: true,
      prayerNotifications: true,
      readingNotifications: true,
      language: 'ar',
      themeMode: 'system',
      autoPlay: false,
      showTranslation: false,
      showTransliteration: false,
      fontSize: 'medium',
      defaultReciterId: '1',
      dailyChallengesNotifications: true,
    );
  }

  UserPreferences copyWith({
    bool? notificationsEnabled,
    bool? prayerNotifications,
    bool? readingNotifications,
    String? language,
    String? themeMode,
    bool? autoPlay,
    bool? showTranslation,
    bool? showTransliteration,
    String? fontSize,
    String? defaultReciterId,
    bool? dailyChallengesNotifications,
  }) {
    return UserPreferences(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      prayerNotifications: prayerNotifications ?? this.prayerNotifications,
      readingNotifications: readingNotifications ?? this.readingNotifications,
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      autoPlay: autoPlay ?? this.autoPlay,
      showTranslation: showTranslation ?? this.showTranslation,
      showTransliteration: showTransliteration ?? this.showTransliteration,
      fontSize: fontSize ?? this.fontSize,
      defaultReciterId: defaultReciterId ?? this.defaultReciterId,
      dailyChallengesNotifications:
          dailyChallengesNotifications ?? this.dailyChallengesNotifications,
    );
  }
}
