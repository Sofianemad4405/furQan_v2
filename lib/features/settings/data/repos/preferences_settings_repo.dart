import 'package:furqan/features/settings/data/models/user_preferences.dart';

abstract class SettingsLocalRepository {
  Future<UserPreferences> getPreferences();
  Future<void> savePreferences(UserPreferences preferences);
}
