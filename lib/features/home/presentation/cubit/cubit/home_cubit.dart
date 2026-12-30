import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/home/domain/entities/daily_challenge_progress.dart';
import 'package:furqan/features/home/domain/entities/daily_challenge_view.dart';
import 'package:furqan/features/home/domain/home_repository.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repo) : super(const HomeState()) {
    _watchHomeData();
  }

  final HomeRepository _repo;
  StreamSubscription? _progressSubscription;
  StreamSubscription? _challengesSubscription;

  void _watchHomeData() {
    _progressSubscription?.cancel();
    _progressSubscription = _repo.watchTodayProgress().listen((progress) {
      emit(state.copyWith(userDailyProgress: progress, isLoading: false));
    }, onError: (e) => log('🔴 Error watching daily progress: $e'));

    _challengesSubscription?.cancel();
    _challengesSubscription = _repo.watchTodayChallenges().listen((challenges) {
      emit(state.copyWith(dailyChallenges: challenges, isLoading: false));
    }, onError: (e) => log('🔴 Error watching daily challenges: $e'));
  }

  Future<void> loadHome({bool silent = false}) async {
    if (isClosed) return;
    if (!silent && state.userDailyProgress == null) {
      emit(state.copyWith(isLoading: true, error: null));
    }
    try {
      final progress = await _repo.getTodayDailyProgress();
      if (isClosed) return;
      final challenges = await _repo.getTodayDailyChallenges();
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          userDailyProgress: progress,
          dailyChallenges: challenges,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      log('🔴 Error loading home: $e');
      String? errorMessage;
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      } else {
        errorMessage = 'errors_general';
      }
      emit(
        state.copyWith(
          isLoading: false,
          error: state.userDailyProgress == null ? errorMessage : null,
        ),
      );
    }
  }

  Future<void> applyActivity({
    required String activityType,
    required Map<String, dynamic> payload,
  }) async {
    try {
      await _repo.applyUserActivity(
        activityType: activityType,
        payload: payload,
      );
    } catch (e) {
      if (isClosed) return;
      log('🔴 Error applying activity: $e');
      String errorMessage = 'errors_general';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(state.copyWith(error: errorMessage));
    }
  }

  Future<void> updateDailyChallengeProgress({
    required int challengeId,
    required int newProgress,
  }) async {
    try {
      // 1. Find the challenge
      final challenge = state.dailyChallenges.firstWhere(
        (c) => c.meta.id == challengeId,
      );
      final currentProgress = challenge.progress.progress;
      final target = challenge.progress.target;

      if (newProgress <= currentProgress) return;

      // 2. Check if challenge is being completed (transition from incomplete to complete)
      final wasCompleted = currentProgress >= target;
      final isNowCompleted = newProgress >= target;
      final justCompleted = !wasCompleted && isNowCompleted;

      // 3. Optimistic update
      final updatedChallenges = state.dailyChallenges.map((c) {
        if (c.meta.id == challengeId) {
          return DailyChallengeView(
            meta: c.meta,
            progress: DailyChallengeProgress(
              challengeId: c.progress.challengeId,
              progress: newProgress,
              target: c.progress.target,
            ),
          );
        }
        return c;
      }).toList();

      emit(state.copyWith(dailyChallenges: updatedChallenges));

      // 4. Update the challenge progress in the database
      await _repo.updateDailyChallengeProgress(
        challengeId: challengeId,
        newProgress: newProgress,
      );
      if (isClosed) return;

      // 5. If challenge just completed, track it in user progress
      if (justCompleted) {
        await _repo.markChallengeCompleted(
          challengeId: challengeId,
          reward: challenge.meta.reward,
        );
        log('🎉 Challenge $challengeId completed!');
      }
    } catch (e) {
      if (isClosed) return;
      log('🔴 Error updating challenge progress: $e');
      // If error, refresh data
      await loadHome();
    }
  }

  /// Reset cubit state for logout/account switch
  void reset() {
    _progressSubscription?.cancel();
    _challengesSubscription?.cancel();
    emit(const HomeState());
  }

  @override
  Future<void> close() {
    _progressSubscription?.cancel();
    _challengesSubscription?.cancel();
    return super.close();
  }
}
