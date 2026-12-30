import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/settings/domain/preferences_settings_repo.dart';
import 'package:furqan/features/settings/domain/profile_settings_repo.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_state.dart';
import 'package:furqan/core/services/notification_service.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._profileRepo, this._localRepo, this._notificationService)
    : super(SettingsState.initial());

  final ProfileSettingsRepository _profileRepo;
  final SettingsLocalRepository _localRepo;
  final NotificationService _notificationService;

  Future<void> loadSettings() async {
    if (isClosed) return;
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final profile = await _profileRepo.getProfile();
      if (isClosed) return;
      final prefs = await _localRepo.getPreferences();
      if (isClosed) return;

      // Sync notification service state with preferences
      await _notificationService.setPrayerNotificationsEnabled(
        prefs.prayerNotifications,
      );
      if (isClosed) return;
      await _notificationService.setKhatmahRemindersEnabled(
        prefs.readingNotifications,
      );
      if (isClosed) return;

      emit(
        state.copyWith(isLoading: false, profile: profile, preferences: prefs),
      );
    } catch (e) {
      if (isClosed) return;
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
      if (isClosed) return;
      await loadSettings();
    } catch (e) {
      if (isClosed) return;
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
    if (isClosed) return;
    try {
      await _profileRepo.uploadProfileImage(
        userId: 'local_user',
        filePath: filePath,
      );
      if (isClosed) return;
      await loadSettings();
    } catch (e) {
      if (isClosed) return;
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

    if (dailyChallengesNotifications != null) {
      try {
        if (dailyChallengesNotifications &&
            !await _notificationService.requestPermissions()) {
          throw StateError('Notifications are disabled');
        }
        if (isClosed) return;
        await _notificationService.setChallengeRemindersEnabled(
          dailyChallengesNotifications,
        );
        if (isClosed) return;
      } catch (_) {
        if (!isClosed) {
          emit(state.copyWith(error: 'challenge_alert_update_failed'));
        }
        return;
      }
    }

    await _localRepo.savePreferences(updated);
    if (isClosed) return;

    // Sync with NotificationService when notification preferences change
    if (prayerNotifications != null) {
      try {
        await _notificationService.setPrayerNotificationsEnabled(
          prayerNotifications,
        );
        if (isClosed) return;
      } catch (_) {
        if (isClosed) return;
        emit(
          state.copyWith(
            preferences: updated,
            error: 'prayer_alert_update_failed',
          ),
        );
        return;
      }
    }

    if (readingNotifications != null) {
      await _notificationService.setKhatmahRemindersEnabled(
        readingNotifications,
      );
      if (isClosed) return;
      if (readingNotifications) {
        // Re-schedule khatmah reminders when enabled
        final isArabic = state.preferences.language == 'ar';
        await _notificationService.scheduleKhatmahReminders(isArabic: isArabic);
        if (isClosed) return;
      }
      log(
        '🔔 Khatmah reminders ${readingNotifications ? "enabled" : "disabled"}',
      );
    }

    if (!isClosed) emit(state.copyWith(preferences: updated));
  }
}
