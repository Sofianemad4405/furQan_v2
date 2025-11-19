import 'package:bloc/bloc.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/settings/presentation/cubit/settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final Prefs _prefs;

  SettingsCubit(this._prefs) : super(const SettingsState()) {
    _loadSettings();
  }

  void _loadSettings() {
    emit(
      state.copyWith(
        showTranslation: _prefs.showTranslation,
        autoPlay: _prefs.autoPlay,
        notificationsPrayer: _prefs.notificationsPrayer,
        notificationsReading: _prefs.notificationsReading,
        notificationsChallenges: _prefs.notificationsChallenges,
        language: _prefs.language,
        selectedReciterId: _prefs.readingModeDefaultReciter.toString(),
      ),
    );
  }

  void toggleShowTranslation(bool value) {
    emit(state.copyWith(showTranslation: value));
    _prefs.saveShowTranslation(value);
  }

  void toggleAutoPlay(bool value) {
    emit(state.copyWith(autoPlay: value));
    _prefs.saveAutoPlay(value);
  }

  void updateNotifications({bool? prayer, bool? reading, bool? challenges}) {
    emit(
      state.copyWith(
        notificationsPrayer: prayer ?? state.notificationsPrayer,
        notificationsReading: reading ?? state.notificationsReading,
        notificationsChallenges: challenges ?? state.notificationsChallenges,
      ),
    );
    if (prayer != null) _prefs.saveNotificationsPrayer(prayer);
    if (reading != null) _prefs.saveNotificationsReading(reading);
    if (challenges != null) _prefs.saveNotificationsChallenges(challenges);
  }

  void updateLanguage(String language) {
    emit(state.copyWith(language: language));
    _prefs.saveLanguage(language);
  }

  void updateReciter(String reciterId) {
    emit(state.copyWith(selectedReciterId: reciterId));
    _prefs.saveReadingModeDefaultReciter(int.tryParse(reciterId) ?? 1);
  }
}
