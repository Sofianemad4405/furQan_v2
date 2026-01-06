import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/dumb/home/data/models/daily_challenge_progress.dart';
import 'package:furqan/core/dumb/home/data/models/daily_challenge_view.dart';
import 'package:furqan/core/dumb/home/data/repo/home_repo_abstract.dart';
import 'package:furqan/core/dumb/home/presentation/cubit/cubit/home_state.dart';

import 'package:bloc/bloc.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repo) : super(const HomeState());

  final HomeRepository _repo;

  Future<void> loadHome() async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final progress = await _repo.getTodayDailyProgress();
      final challenges = await _repo.getTodayDailyChallenges();
      log(challenges.toString());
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
      // Don't emit error if we already have data (keep old data)
      // Only emit error if it's the first load and it failed
      emit(
        state.copyWith(
          isLoading: false,
          error: state.userDailyProgress == null ? errorMessage : null,
        ),
      );
    }
  }

  Future<void> applyActivity({
    required String type,
    required int amount,
  }) async {
    try {
      await _repo.applyUserActivity(type: type, amount: amount);
      await loadHome(); // refresh from source of truth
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
      // optimistic update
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

      // update DB
      await _repo.updateDailyChallengeProgress(
        challengeId: challengeId,
        newProgress: newProgress,
      );
    } catch (e) {
      // fallback: reload from source of truth
      await loadHome();
    }
  }
}
