import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/stats/domain/stats_enums.dart';
import '../../domain/repo/stats_repo.dart';
import 'stats_state.dart';

export 'stats_state.dart';
export 'package:furqan/features/stats/domain/stats_enums.dart';

import 'package:furqan/core/services/achievement_engine.dart';

class StatsCubit extends Cubit<StatsState> {
  final StatsRepository _repo;
  final AchievementEngine _achievementEngine;

  StatsCubit(this._repo, this._achievementEngine) : super(StatsState.initial());

  Future<void> loadStats() async {
    if (isClosed) return;

    try {
      final monthly = await _repo.getMonthlyStats();
      if (isClosed) return;
      final last7Days = await _repo.getLast7DaysStats();
      if (isClosed) return;

      // Check for newly unlocked achievements to celebrate
      final hasNewAchievements = await _achievementEngine.hasNewAchievements();
      if (isClosed) return;

      emit(
        state.copyWith(
          isLoading: false,
          monthlyStats: monthly,
          last7Days: last7Days,
          hasNewAchievements: hasNewAchievements,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      log('🔴 Error loading stats: $e');
      String errorMessage = 'errors_general';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(state.copyWith(isLoading: false, error: errorMessage));
    }
  }

  Future<void> acknowledgeCelebrations() async {
    await _achievementEngine.acknowledgeCelebrations();
    if (isClosed) return;
    emit(state.copyWith(hasNewAchievements: false));
  }

  Future<void> changePeriod(StatsPeriod period) async {
    if (isClosed) return;
    if (state.period == period) return;

    emit(state.copyWith(period: period));

    try {
      switch (period) {
        case StatsPeriod.last7Days:
          if (state.last7Days.isEmpty) {
            emit(state.copyWith(isLoading: true));
            final data = await _repo.getLast7DaysStats();
            if (isClosed) return;
            emit(state.copyWith(isLoading: false, last7Days: data));
          }
          break;

        case StatsPeriod.weekly:
          if (state.weeklyStats.isEmpty) {
            emit(state.copyWith(isLoading: true));
            final data = await _repo.getMonthlyWeeklyStats();
            if (isClosed) return;
            emit(state.copyWith(isLoading: false, weeklyStats: data));
          }
          break;

        case StatsPeriod.monthly:
          // monthly stats already loaded
          break;

        case StatsPeriod.specificDate:
          // Handled separately via loadStatsByDate
          break;
      }
    } catch (e) {
      if (isClosed) return;
      log('🔴 Error changing stats period: $e');
      String errorMessage = 'errors_general';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(state.copyWith(isLoading: false, error: errorMessage));
    }
  }

  Future<void> loadStatsByDate(DateTime date) async {
    if (isClosed) return;
    emit(
      state.copyWith(
        isLoading: true,
        period: StatsPeriod.specificDate,
        selectedDate: date,
      ),
    );

    try {
      final stats = await _repo.getStatsByDate(date);
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, dateStats: stats));
    } catch (e) {
      if (isClosed) return;
      log('🔴 Error loading stats by date: $e');
      String errorMessage = 'errors_general';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(state.copyWith(isLoading: false, error: errorMessage));
    }
  }

  /// Change the metric displayed in charts
  void changeChartMetric(ChartMetric metric) {
    if (state.selectedMetric == metric) return;
    emit(state.copyWith(selectedMetric: metric));
  }

  /// Reset cubit state for logout/account switch
  void reset() {
    emit(StatsState.initial());
  }
}
