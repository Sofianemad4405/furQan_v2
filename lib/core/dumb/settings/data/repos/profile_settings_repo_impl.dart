import 'package:furqan/core/dumb/settings/data/models/user_profile.dart';
import 'package:furqan/core/dumb/settings/data/repos/profile_settings_repo.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';

class ProfileSettingsRepositoryImpl implements ProfileSettingsRepository {
  final SupabaseClient _supabase;

  ProfileSettingsRepositoryImpl(this._supabase);

  @override
  Future<UserProfile> getProfile() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final response = await _supabase
        .from('user_progress')
        .select('user_id, name, email, profile_image, created_at')
        .eq('user_id', userId)
        .maybeSingle();

    if (response == null) {
      return UserProfile(
        id: userId,
        name: '',
        email: _supabase.auth.currentUser?.email ?? '',
        profileImage: null,
        createdAt: DateTime.now(),
      );
    }

    return UserProfile(
      id: response['user_id'] as String,
      name: response['name'] as String? ?? '',
      email: response['email'] as String? ?? '',
      profileImage: response['profile_image'] as String?,
      createdAt: DateTime.parse(response['created_at'] as String),
    );
  }

  @override
  Future<void> updateProfile({String? name, String? email}) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (email != null) updates['email'] = email;

    if (updates.isNotEmpty) {
      await _supabase.from('user_progress').upsert({
        'user_id': userId,
        ...updates,
      }, onConflict: 'user_id');
    }
  }

  @override
  Future<void> uploadProfileImage({
    required String userId,
    required String filePath,
  }) async {
    final file = File(filePath);
    final fileName = 'profile_$userId.${filePath.split('.').last}';

    // Upload to Supabase storage
    await _supabase.storage
        .from('avatars')
        .upload(fileName, file, fileOptions: const FileOptions(upsert: true));

    // Get public URL
    final publicUrl = _supabase.storage.from('avatars').getPublicUrl(fileName);

    // Update user_progress table with the URL
    await _supabase.from('user_progress').upsert({
      'user_id': userId,
      'profile_image': publicUrl,
    }, onConflict: 'user_id');
  }
}
