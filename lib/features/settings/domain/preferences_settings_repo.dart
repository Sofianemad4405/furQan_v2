import 'package:furqan/features/settings/domain/entities/user_preferences.dart';

abstract class SettingsLocalRepository {
  Future<UserPreferences> getPreferences();
  Future<void> savePreferences(UserPreferences preferences);
}
