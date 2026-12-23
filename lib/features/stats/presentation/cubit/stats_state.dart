import 'package:furqan/features/stats/domain/stats_enums.dart';
import 'package:furqan/features/stats/domain/entities/monthly_stats.dart';
import 'package:furqan/features/stats/domain/entities/weekly_stats.dart';
import 'package:furqan/features/home/domain/entities/today_stats.dart';

class StatsState {
  final bool isLoading;
  final StatsPeriod period;
  final ChartMetric selectedMetric;
  final MonthlyStats? monthlyStats;
  final List<DailyStatPoint> last7Days;
  final List<WeeklyStatPoint> weeklyStats;
  final DateTime? selectedDate;
  final TodayStats? dateStats;
  final bool hasNewAchievements;
  final String? error;

  const StatsState({
    required this.isLoading,
    required this.period,
    required this.selectedMetric,
    this.monthlyStats,
    this.last7Days = const [],
    this.weeklyStats = const [],
    this.selectedDate,
    this.dateStats,
    this.hasNewAchievements = false,
    this.error,
  });

  factory StatsState.initial() {
    return const StatsState(
      isLoading: false,
      period: StatsPeriod.last7Days,
      selectedMetric: ChartMetric.ayahsRead,
    );
  }

  StatsState copyWith({
    bool? isLoading,
    StatsPeriod? period,
    ChartMetric? selectedMetric,
    MonthlyStats? monthlyStats,
    List<DailyStatPoint>? last7Days,
    List<WeeklyStatPoint>? weeklyStats,
    DateTime? selectedDate,
    TodayStats? dateStats,
    bool? hasNewAchievements,
    String? error,
  }) {
    return StatsState(
      isLoading: isLoading ?? this.isLoading,
      period: period ?? this.period,
      selectedMetric: selectedMetric ?? this.selectedMetric,
      monthlyStats: monthlyStats ?? this.monthlyStats,
      last7Days: last7Days ?? this.last7Days,
      weeklyStats: weeklyStats ?? this.weeklyStats,
      selectedDate: selectedDate ?? this.selectedDate,
      dateStats: dateStats ?? this.dateStats,
      hasNewAchievements: hasNewAchievements ?? this.hasNewAchievements,
      error: error,
    );
  }
}
