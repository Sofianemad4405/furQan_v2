import 'package:equatable/equatable.dart';
import 'package:furqan/features/home/domain/entities/daily_challenge_view.dart';
import 'package:furqan/features/home/data/models/user_daily_progress.dart';

class HomeState extends Equatable {
  final bool isLoading;
  final UserDailyProgress? userDailyProgress;
  final List<DailyChallengeView> dailyChallenges;
  final String? error;

  const HomeState({
    this.isLoading = true,
    this.userDailyProgress,
    this.dailyChallenges = const [],
    this.error,
  });

  HomeState copyWith({
    bool? isLoading,
    UserDailyProgress? userDailyProgress,
    List<DailyChallengeView>? dailyChallenges,
    String? error,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      userDailyProgress: userDailyProgress ?? this.userDailyProgress,
      dailyChallenges: dailyChallenges ?? this.dailyChallenges,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    userDailyProgress,
    dailyChallenges,
    error,
  ];
}
