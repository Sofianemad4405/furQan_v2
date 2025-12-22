import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/dumb/settings/data/repos/preferences_settings_repo.dart';
import 'package:furqan/core/dumb/settings/data/repos/profile_settings_repo.dart';
import 'package:furqan/core/dumb/settings/presentation/cubit/cubit/user_settings_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._profileRepo, this._localRepo)
    : super(SettingsState.initial());

  final ProfileSettingsRepository _profileRepo;
  final SettingsLocalRepository _localRepo;
  final supabase = sl<SupabaseClient>();

  Future<void> loadSettings() async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final profile = await _profileRepo.getProfile();
      final prefs = await _localRepo.getPreferences();

      emit(
        state.copyWith(isLoading: false, profile: profile, preferences: prefs),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  // -------- Profile (Server) --------
  Future<void> updateProfile({String? name, String? email}) async {
    await _profileRepo.updateProfile(name: name, email: email);
    await loadSettings();
  }

  Future<void> uploadAvatar({required String filePath}) async {
    final userId = supabase.auth.currentUser!.id;
    await _profileRepo.uploadProfileImage(userId: userId, filePath: filePath);
    await loadSettings();
  }

  // -------- Preferences (Local) --------
  Future<void> updatePreferences({
    bool? notificationsEnabled,
    bool? prayerNotifications,
    bool? readingNotifications,
    bool? showTranslation,
    bool? autoPlay,
    String? language,
    String? themeMode,
    String? fontSize,
    String? defaultReciterId,
    bool? dailyChallengesNotifications,
  }) async {
    final updated = state.preferences.copyWith(
      notificationsEnabled: notificationsEnabled,
      prayerNotifications: prayerNotifications,
      readingNotifications: readingNotifications,
      autoPlay: autoPlay,
      language: language,
      themeMode: themeMode,
      showTranslation: showTranslation,
      fontSize: fontSize,
      defaultReciterId: defaultReciterId,
      dailyChallengesNotifications: dailyChallengesNotifications,
    );

    await _localRepo.savePreferences(updated);

    emit(state.copyWith(preferences: updated));
  }
}
