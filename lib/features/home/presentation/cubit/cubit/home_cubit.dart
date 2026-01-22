import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/home/data/models/daily_challenge_progress.dart';
import 'package:furqan/features/home/data/models/daily_challenge_view.dart';
import 'package:furqan/features/home/data/repo/home_repo_abstract.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_state.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repo, this._userProgressRepo) : super(const HomeState()) {
    _watchHomeData();
  }

  final HomeRepository _repo;
  final UserProgressRepository _userProgressRepo;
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
    if (!silent && state.userDailyProgress == null) {
      emit(state.copyWith(isLoading: true, error: null));
    }
    try {
      final progress = await _repo.getTodayDailyProgress();
      final challenges = await _repo.getTodayDailyChallenges();
      emit(
        state.copyWith(
          isLoading: false,
          userDailyProgress: progress,
          dailyChallenges: challenges,
        ),
      );
    } catch (e) {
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
      // 1. Find the challenge to get its type
      final challenge = state.dailyChallenges.firstWhere(
        (c) => c.meta.id == challengeId,
      );
      final currentProgress = challenge.progress.progress;
      final increment = newProgress - currentProgress;

      if (increment <= 0) return;

      // 2. Optimistic update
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

      // 3. Apply as user activity to the repository
      // This will handle hassanat, cumulative stats, and cross-challenge updates
      String activityType = challenge.meta.type;

      // Map 'read_quran' to 'read_ayah' or similar if needed,
      // but LocalUserProgressRepository can be updated to handle 'read_quran' directly.
      await _userProgressRepo.applyUserActivity(
        activityType: activityType,
        payload: CountPayload(count: increment),
      );

      // 4. Also update the specific challenge directly to be safe
      // (though applyUserActivity should have done it via the DAO)
      await _repo.updateDailyChallengeProgress(
        challengeId: challengeId,
        newProgress: newProgress,
      );
    } catch (e) {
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
