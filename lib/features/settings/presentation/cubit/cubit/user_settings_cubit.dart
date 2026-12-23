import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/settings/data/repos/preferences_settings_repo.dart';
import 'package:furqan/features/settings/data/repos/profile_settings_repo.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_state.dart';
import 'package:furqan/core/services/notification_service.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._profileRepo, this._localRepo)
    : super(SettingsState.initial());

  final ProfileSettingsRepository _profileRepo;
  final SettingsLocalRepository _localRepo;
  final NotificationService _notificationService = NotificationService();

  Future<void> loadSettings() async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final profile = await _profileRepo.getProfile();
      final prefs = await _localRepo.getPreferences();

      // Sync notification service state with preferences
      await _notificationService.setPrayerNotificationsEnabled(
        prefs.prayerNotifications,
      );
      await _notificationService.setChallengeRemindersEnabled(
        prefs.dailyChallengesNotifications,
      );
      await _notificationService.setKhatmahRemindersEnabled(
        prefs.readingNotifications,
      );

      emit(
        state.copyWith(isLoading: false, profile: profile, preferences: prefs),
      );
    } catch (e) {
      log('🔴 Error loading settings: $e');
      String errorMessage = 'errors_general';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(state.copyWith(isLoading: false, error: errorMessage));
    }
  }

  // -------- Profile (Server) --------
  Future<void> updateProfile({String? name, String? email}) async {
    try {
      await _profileRepo.updateProfile(name: name, email: email);
      await loadSettings();
    } catch (e) {
      log('🔴 Error updating profile: $e');
      String errorMessage = 'errors_general';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(state.copyWith(error: errorMessage));
    }
  }

  Future<void> uploadAvatar({required String filePath}) async {
    try {
      await _profileRepo.uploadProfileImage(
        userId: 'local_user',
        filePath: filePath,
      );
      await loadSettings();
    } catch (e) {
      log('🔴 Error uploading avatar: $e');
      String errorMessage = 'errors_general';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(state.copyWith(error: errorMessage));
    }
  }

  // -------- Preferences (Local) --------
  Future<void> updatePreferences({
    bool? notificationsEnabled,
    bool? prayerNotifications,
    bool? readingNotifications,
    bool? showTranslation,
    bool? showTransliteration,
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
      showTransliteration: showTransliteration,
      fontSize: fontSize,
      defaultReciterId: defaultReciterId,
      dailyChallengesNotifications: dailyChallengesNotifications,
    );

    await _localRepo.savePreferences(updated);

    // Sync with NotificationService when notification preferences change
    if (prayerNotifications != null) {
      try {
        await _notificationService.setPrayerNotificationsEnabled(prayerNotifications);
      } catch (_) {
        emit(state.copyWith(preferences: updated, error: 'prayer_alert_update_failed'));
        return;
      }
    }

    if (dailyChallengesNotifications != null) {
      await _notificationService.setChallengeRemindersEnabled(
        dailyChallengesNotifications,
      );
      if (dailyChallengesNotifications) {
        // Re-schedule challenge reminders when enabled
        await _notificationService.scheduleDailyChallengeReminders();
      }
      log(
        '🔔 Challenge reminders ${dailyChallengesNotifications ? "enabled" : "disabled"}',
      );
    }

    if (readingNotifications != null) {
      await _notificationService.setKhatmahRemindersEnabled(
        readingNotifications,
      );
      if (readingNotifications) {
        // Re-schedule khatmah reminders when enabled
        final isArabic = state.preferences.language == 'ar';
        await _notificationService.scheduleKhatmahReminders(isArabic: isArabic);
      }
      log(
        '🔔 Khatmah reminders ${readingNotifications ? "enabled" : "disabled"}',
      );
    }

    emit(state.copyWith(preferences: updated));
  }
}
