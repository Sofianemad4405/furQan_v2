import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/features/settings/data/models/user_preferences.dart';
import 'package:furqan/features/settings/data/repos/preferences_settings_repo.dart';

class SettingsLocalRepositoryImpl implements SettingsLocalRepository {
  final SharedPreferences _prefs;

  SettingsLocalRepositoryImpl(this._prefs);

  static const _notificationsEnabled = 'notifications_enabled';
  static const _prayerNotifications = 'prayer_notifications';
  static const _readingNotifications = 'reading_notifications';
  static const _language = 'language';
  static const _themeMode = 'theme_mode';
  static const _autoPlay = 'auto_play';
  static const _showTranslation = 'show_translation';
  static const _showTransliteration = 'show_transliteration';
  static const _fontSize = 'font_size';
  static const _defaultReciterId = 'default_reciter_id';
  static const _dailyChallengesNotifications = 'daily_challenges_notifications';

  @override
  Future<UserPreferences> getPreferences() async {
    return UserPreferences(
      notificationsEnabled: _prefs.getBool(_notificationsEnabled) ?? true,
      prayerNotifications: _prefs.getBool(_prayerNotifications) ?? true,
      readingNotifications: _prefs.getBool(_readingNotifications) ?? true,
      language: _prefs.getString(_language) ?? 'ar',
      themeMode: _prefs.getString(_themeMode) ?? 'system',
      autoPlay: _prefs.getBool(_autoPlay) ?? false,
      showTranslation: _prefs.getBool(_showTranslation) ?? false,
      showTransliteration: _prefs.getBool(_showTransliteration) ?? false,
      fontSize: _prefs.getString(_fontSize) ?? 'medium',
      defaultReciterId: _prefs.getString(_defaultReciterId) ?? '1',
      dailyChallengesNotifications:
          _prefs.getBool(_dailyChallengesNotifications) ?? true,
    );
  }

  @override
  Future<void> savePreferences(UserPreferences preferences) async {
    await _prefs.setBool(
      _notificationsEnabled,
      preferences.notificationsEnabled,
    );
    await _prefs.setBool(_prayerNotifications, preferences.prayerNotifications);
    await _prefs.setBool(
      _readingNotifications,
      preferences.readingNotifications,
    );
    await _prefs.setString(_language, preferences.language);
    await _prefs.setString(_themeMode, preferences.themeMode);
    await _prefs.setBool(_autoPlay, preferences.autoPlay);
    await _prefs.setBool(_showTranslation, preferences.showTranslation);
    await _prefs.setBool(_showTransliteration, preferences.showTransliteration);
    await _prefs.setString(_fontSize, preferences.fontSize);
    await _prefs.setString(_defaultReciterId, preferences.defaultReciterId);
    await _prefs.setBool(
      _dailyChallengesNotifications,
      preferences.dailyChallengesNotifications,
    );
  }
}
