// import 'dart:developer';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:furqan/features/stats/data/enums/stats_enums.dart';
// import 'package:furqan/features/stats/domain/repo/stats_repo.dart';
// import 'package:furqan/features/stats/presentation/cubit/stats_state.dart';
// export 'package:furqan/features/stats/data/enums/stats_enums.dart';

// import 'package:furqan/core/services/achievement_engine.dart';

// class StatsCubit extends Cubit<StatsState> {
//   final StatsRepository _repo;
//   final AchievementEngine _achievementEngine;

//   StatsCubit(this._repo, this._achievementEngine) : super(StatsState.initial());

//   Future<void> loadStats() async {
//     emit(state.copyWith(isLoading: true, error: null));

//     try {
//       final monthly = await _repo.getMonthlyStats();

//       // Check for newly unlocked achievements to celebrate
//       final newAchievements = await _achievementEngine
//           .getNewlyUnlockedAchievements();

//       emit(
//         state.copyWith(
//           isLoading: false,
//           monthlyStats: monthly,
//           newAchievements: newAchievements,
//         ),
//       );
//     } catch (e) {
//       log('🔴 Error loading stats: $e');
//       String errorMessage = 'errors_general';
//       if (e.toString().contains('SocketException') ||
//           e.toString().contains('network_error')) {
//         errorMessage = 'errors_network';
//       }
//       emit(state.copyWith(isLoading: false, error: errorMessage));
//     }
//   }

//   Future<void> acknowledgeCelebrations() async {
//     await _achievementEngine.acknowledgeCelebrations();
//     emit(state.copyWith(newAchievements: []));
//   }

//   Future<void> changePeriod(StatsPeriod period) async {
//     if (state.period == period) return;

//     emit(state.copyWith(period: period));

//     try {
//       switch (period) {
//         case StatsPeriod.last7Days:
//           if (state.last7Days.isEmpty) {
//             emit(state.copyWith(isLoading: true));
//             final data = await _repo.getLast7DaysStats();
//             emit(state.copyWith(isLoading: false, last7Days: data));
//           }
//           break;

//         case StatsPeriod.weekly:
//           if (state.weeklyStats.isEmpty) {
//             emit(state.copyWith(isLoading: true));
//             final data = await _repo.getMonthlyWeeklyStats();
//             emit(state.copyWith(isLoading: false, weeklyStats: data));
//           }
//           break;

//         case StatsPeriod.monthly:
//           // monthly stats already loaded
//           break;

//         case StatsPeriod.specificDate:
//           // Handled separately via loadStatsByDate
//           break;
//       }
//     } catch (e) {
//       log('🔴 Error changing stats period: $e');
//       String errorMessage = 'errors_general';
//       if (e.toString().contains('SocketException') ||
//           e.toString().contains('network_error')) {
//         errorMessage = 'errors_network';
//       }
//       emit(state.copyWith(isLoading: false, error: errorMessage));
//     }
//   }

//   Future<void> loadStatsByDate(DateTime date) async {
//     emit(
//       state.copyWith(
//         isLoading: true,
//         period: StatsPeriod.specificDate,
//         selectedDate: date,
//       ),
//     );

//     try {
//       final stats = await _repo.getStatsByDate(date);
//       emit(state.copyWith(isLoading: false, dateStats: stats));
//     } catch (e) {
//       log('🔴 Error loading stats by date: $e');
//       String errorMessage = 'errors_general';
//       if (e.toString().contains('SocketException') ||
//           e.toString().contains('network_error')) {
//         errorMessage = 'errors_network';
//       }
//       emit(state.copyWith(isLoading: false, error: errorMessage));
//     }
//   }

//   /// Change the metric displayed in charts
//   void changeChartMetric(ChartMetric metric) {
//     if (state.selectedMetric == metric) return;
//     emit(state.copyWith(selectedMetric: metric));
//   }

//   /// Reset cubit state for logout/account switch
//   void reset() {
//     emit(StatsState.initial());
//   }
// }
