import 'package:equatable/equatable.dart';
import 'package:furqan/features/settings/domain/entities/user_preferences.dart';
import 'package:furqan/features/settings/domain/entities/user_profile.dart';

class SettingsState extends Equatable {
  final bool isLoading;
  final String? error;
  final UserProfile? profile;
  final UserPreferences preferences;

  const SettingsState({
    required this.isLoading,
    this.error,
    this.profile,
    required this.preferences,
  });

  factory SettingsState.initial() {
    return SettingsState(
      isLoading: false,
      error: null,
      profile: null,
      preferences: UserPreferences.initial(),
    );
  }

  SettingsState copyWith({
    bool? isLoading,
    String? error,
    UserProfile? profile,
    UserPreferences? preferences,
  }) {
    return SettingsState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      profile: profile ?? this.profile,
      preferences: preferences ?? this.preferences,
    );
  }

  @override
  List<Object?> get props => [isLoading, error, profile, preferences];
}
