import 'package:furqan/core/dumb/settings/data/models/user_profile.dart';
import 'package:furqan/core/dumb/settings/data/repos/profile_settings_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalProfileSettingsRepositoryImpl implements ProfileSettingsRepository {
  final SharedPreferences _prefs;

  LocalProfileSettingsRepositoryImpl(this._prefs);

  static const _nameKey = 'user_name';
  static const _emailKey = 'user_email';
  static const _photoKey = 'user_photo';
  static const _createdAtKey = 'user_created_at';

  @override
  Future<UserProfile> getProfile() async {
    final name = _prefs.getString(_nameKey) ?? '';
    final email = _prefs.getString(_emailKey) ?? '';
    final photo = _prefs.getString(_photoKey);
    final createdAtStr = _prefs.getString(_createdAtKey);

    DateTime createdAt;
    if (createdAtStr != null) {
      createdAt = DateTime.parse(createdAtStr);
    } else {
      createdAt = DateTime.now();
      await _prefs.setString(_createdAtKey, createdAt.toIso8601String());
    }

    return UserProfile(
      id: 'local_user',
      name: name,
      email: email,
      profileImage: photo,
      createdAt: createdAt,
    );
  }

  @override
  Future<void> updateProfile({String? name, String? email}) async {
    if (name != null) await _prefs.setString(_nameKey, name);
    if (email != null) await _prefs.setString(_emailKey, email);
  }

  @override
  Future<void> uploadProfileImage({
    required String userId,
    required String filePath,
  }) async {
    // For local mode, we could copy the file to app docs directory
    // and save the path as the "photo URL"
    await _prefs.setString(_photoKey, filePath);
  }
}
