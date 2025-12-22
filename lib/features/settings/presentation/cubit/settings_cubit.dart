import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';
import 'package:furqan/features/settings/data/models/user_settings.dart';
import 'package:furqan/features/settings/data/repositories/settings_repository.dart';
import 'package:furqan/features/settings/presentation/cubit/settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final Prefs _prefs;
  final SettingsRepository _settingsRepository;
  final UserProgressRepository _userProgressRepository;
  final LocaleCubit? _localeCubit;

  SettingsCubit(
    this._prefs,
    this._settingsRepository,
    this._userProgressRepository, {
    LocaleCubit? localeCubit,
  }) : _localeCubit = localeCubit,
       super(const SettingsState()) {
    init();
  }

  /// Initialize settings from Supabase
  Future<void> init() async {
    emit(state.copyWith(isLoading: true));
    try {
      // Fetch from Supabase
      final settings = await _settingsRepository.getUserSettings();
      final userProgress = await _userProgressRepository.getUserProgress();

      if (settings != null) {
        // Update state with Supabase data
        emit(
          state.copyWith(
            showTranslation: settings.showTranslation ?? true,
            autoPlay: settings.autoPlay ?? true,
            notificationsPrayer: settings.notificationsPrayer ?? true,
            notificationsReading: settings.notificationsReading ?? true,
            notificationsChallenges: settings.notificationsChallenges ?? false,
            language: settings.translationLanguage ?? 'ar',
            selectedReciterId: settings.defaultReciterId ?? '1',
            fontSize: settings.fontSize ?? 'medium',
            isLoading: false,
            userProgress: userProgress,
          ),
        );

        // Also update local prefs for offline access
        await _syncToLocalPrefs(settings);
      } else {
        // Fallback to local prefs
        _loadFromLocalPrefs();
      }
    } catch (e) {
      // On error, load from local prefs
      _loadFromLocalPrefs();
    }
  }

  /// Load settings from local preferences (fallback)
  void _loadFromLocalPrefs() {
    emit(
      state.copyWith(
        showTranslation: _prefs.showTranslation,
        autoPlay: _prefs.autoPlay,
        notificationsPrayer: _prefs.notificationsPrayer,
        notificationsReading: _prefs.notificationsReading,
        notificationsChallenges: _prefs.notificationsChallenges,
        language: _prefs.locale ?? 'ar',
        selectedReciterId: _prefs.readingModeDefaultReciter.toString(),
        isLoading: false,
      ),
    );
  }

  /// Sync Supabase settings to local prefs
  Future<void> _syncToLocalPrefs(UserSettings settings) async {
    if (settings.showTranslation != null) {
      await _prefs.saveShowTranslation(settings.showTranslation!);
    }
    if (settings.autoPlay != null) {
      await _prefs.saveAutoPlay(settings.autoPlay!);
    }
    if (settings.notificationsPrayer != null) {
      await _prefs.saveNotificationsPrayer(settings.notificationsPrayer!);
    }
    if (settings.notificationsReading != null) {
      await _prefs.saveNotificationsReading(settings.notificationsReading!);
    }
    if (settings.notificationsChallenges != null) {
      await _prefs.saveNotificationsChallenges(
        settings.notificationsChallenges!,
      );
    }
    if (settings.translationLanguage != null) {
      await _prefs.saveLocale(settings.translationLanguage!);
    }
    if (settings.defaultReciterId != null) {
      await _prefs.saveReadingModeDefaultReciter(
        int.tryParse(settings.defaultReciterId!) ?? 1,
      );
    }
  }

  // ========================================
  // GETTERS
  // ========================================

  bool get showTranslation => state.showTranslation;
  bool get autoPlay => state.autoPlay;
  bool get notificationsPrayer => state.notificationsPrayer;
  bool get notificationsReading => state.notificationsReading;
  bool get notificationsChallenges => state.notificationsChallenges;
  String get language => state.language;
  String get selectedReciterId => state.selectedReciterId;
  String get fontSize => state.fontSize;

  // ========================================
  // SETTERS (with Supabase sync)
  // ========================================

  Future<void> toggleShowTranslation(bool value) async {
    emit(state.copyWith(showTranslation: value));
    await _prefs.saveShowTranslation(value);
    await _settingsRepository.updateShowTranslation(value);
  }

  Future<void> toggleAutoPlay(bool value) async {
    emit(state.copyWith(autoPlay: value));
    await _prefs.saveAutoPlay(value);
    await _settingsRepository.updateAutoPlay(value);
  }

  Future<void> updateNotifications({
    bool? prayer,
    bool? reading,
    bool? challenges,
  }) async {
    emit(
      state.copyWith(
        notificationsPrayer: prayer ?? state.notificationsPrayer,
        notificationsReading: reading ?? state.notificationsReading,
        notificationsChallenges: challenges ?? state.notificationsChallenges,
      ),
    );

    if (prayer != null) {
      await _prefs.saveNotificationsPrayer(prayer);
      await _settingsRepository.updateNotificationPrayer(prayer);
    }
    if (reading != null) {
      await _prefs.saveNotificationsReading(reading);
      await _settingsRepository.updateNotificationReading(reading);
    }
    if (challenges != null) {
      await _prefs.saveNotificationsChallenges(challenges);
      await _settingsRepository.updateNotificationChallenges(challenges);
    }
  }

  /// Update language - this also updates the LocaleCubit
  Future<void> updateLanguage(BuildContext context, String languageCode) async {
    emit(state.copyWith(language: languageCode));
    await _prefs.saveLocale(languageCode);
    await _settingsRepository.updateTranslationLanguage(languageCode);

    // Update LocaleCubit to trigger app-wide rebuild
    if (_localeCubit != null) {
      await _localeCubit.changeLocale(context, languageCode);
    }
  }

  Future<void> updateReciter(String reciterId) async {
    emit(state.copyWith(selectedReciterId: reciterId));
    await _prefs.saveReadingModeDefaultReciter(int.tryParse(reciterId) ?? 1);
    await _settingsRepository.updateDefaultReciter(reciterId);
  }

  Future<void> updateFontSize(String fontSize) async {
    emit(state.copyWith(fontSize: fontSize));
    await _settingsRepository.updateFontSize(fontSize);
  }

  /// Refresh settings from Supabase
  Future<void> refresh() async {
    await init();
  }
}
