import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  final bool showTranslation;
  final bool autoPlay;
  final bool notificationsPrayer;
  final bool notificationsReading;
  final bool notificationsChallenges;
  final String language;
  final String selectedReciterId;
  final String fontSize;
  final bool isLoading;

  const SettingsState({
    this.showTranslation = true,
    this.autoPlay = true,
    this.notificationsPrayer = true,
    this.notificationsReading = true,
    this.notificationsChallenges = false,
    this.language = 'ar',
    this.selectedReciterId = '1',
    this.fontSize = 'medium',
    this.isLoading = false,
  });

  SettingsState copyWith({
    bool? showTranslation,
    bool? autoPlay,
    bool? notificationsPrayer,
    bool? notificationsReading,
    bool? notificationsChallenges,
    String? language,
    String? selectedReciterId,
    String? fontSize,
    bool? isLoading,
  }) {
    return SettingsState(
      showTranslation: showTranslation ?? this.showTranslation,
      autoPlay: autoPlay ?? this.autoPlay,
      notificationsPrayer: notificationsPrayer ?? this.notificationsPrayer,
      notificationsReading: notificationsReading ?? this.notificationsReading,
      notificationsChallenges:
          notificationsChallenges ?? this.notificationsChallenges,
      language: language ?? this.language,
      selectedReciterId: selectedReciterId ?? this.selectedReciterId,
      fontSize: fontSize ?? this.fontSize,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object> get props => [
    showTranslation,
    autoPlay,
    notificationsPrayer,
    notificationsReading,
    notificationsChallenges,
    language,
    selectedReciterId,
    fontSize,
    isLoading,
  ];
}
