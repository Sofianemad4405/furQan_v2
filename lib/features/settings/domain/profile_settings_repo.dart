import 'package:furqan/features/settings/domain/entities/user_profile.dart';

abstract class ProfileSettingsRepository {
  Future<UserProfile> getProfile();
  Future<void> updateProfile({String? name, String? email});
  Future<void> uploadProfileImage({
    required String userId,
    required String filePath,
  });
}
