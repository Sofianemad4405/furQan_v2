import 'package:furqan/features/settings/data/models/user_settings.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository for managing user settings in Supabase
class SettingsRepository {
  final SupabaseClient _supabase;

  SettingsRepository(this._supabase);

  /// Get current user ID
  String? get _currentUserId => _supabase.auth.currentUser?.id;

  /// Fetch user settings from Supabase
  Future<UserSettings?> getUserSettings() async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final response = await _supabase
          .from('user_settings')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) {
        // No settings found, create default settings
        return await _createDefaultSettings(userId);
      }

      return UserSettings.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch user settings: $e');
    }
  }

  /// Create default settings for a new user
  Future<UserSettings> _createDefaultSettings(String userId) async {
    final defaultSettings = UserSettings(
      userId: userId,
      autoPlay: true,
      notificationsPrayer: true,
      notificationsReading: true,
      notificationsChallenges: false,
      fontSize: 'medium',
      defaultReciterId: '1',
      translationLanguage: 'ar',
      showTranslation: true,
    );

    await _supabase.from('user_settings').insert(defaultSettings.toJson());
    return defaultSettings;
  }

  /// Update user settings in Supabase
  Future<void> updateSettings(UserSettings settings) async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      await _supabase
          .from('user_settings')
          .upsert(settings.toJson())
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to update user settings: $e');
    }
  }

  /// Update a specific setting field
  Future<void> updateSetting(String field, dynamic value) async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      await _supabase
          .from('user_settings')
          .update({field: value})
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to update setting $field: $e');
    }
  }

  /// Update translation language (locale)
  Future<void> updateTranslationLanguage(String languageCode) async {
    await updateSetting('translation_language', languageCode);
  }

  /// Update auto play setting
  Future<void> updateAutoPlay(bool value) async {
    await updateSetting('auto_play', value);
  }

  /// Update show translation setting
  Future<void> updateShowTranslation(bool value) async {
    await updateSetting('show_translation', value);
  }

  /// Update notification settings
  Future<void> updateNotificationPrayer(bool value) async {
    await updateSetting('notifications_prayer', value);
  }

  Future<void> updateNotificationReading(bool value) async {
    await updateSetting('notifications_reading', value);
  }

  Future<void> updateNotificationChallenges(bool value) async {
    await updateSetting('notifications_challenges', value);
  }

  /// Update default reciter
  Future<void> updateDefaultReciter(String reciterId) async {
    await updateSetting('default_reciter_id', reciterId);
  }

  /// Update font size
  Future<void> updateFontSize(String fontSize) async {
    await updateSetting('font_size', fontSize);
  }
}
