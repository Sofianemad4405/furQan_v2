/// User event model for achievement tracking
class UserEvent {
  final String type;
  final String? value;
  final Map<String, dynamic>? metadata;

  const UserEvent({required this.type, this.value, this.metadata});

  /// Event types
  static const String surahCompleted = 'surah_completed';
  static const String dhikrCompleted = 'dhikr_completed';
  static const String duaCompleted = 'dua_completed';
  static const String challengeCompleted = 'challenge_completed';
  static const String readingSessionEnded = 'reading_session_ended';
  static const String dailyActivity = 'daily_activity';
  static const String ayahRead = 'ayah_read';
}
