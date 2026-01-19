import 'package:furqan/core/dumb/stats/data/enums/stats_enums.dart';
import 'package:furqan/core/dumb/stats/data/models/monthly_stats.dart';
import 'package:furqan/core/dumb/stats/data/models/weekly_stats.dart';
import 'package:furqan/features/home/presentation/models/today_stats.dart';
import 'package:furqan/data/local/databases/app_data_base.dart';

class StatsState {
  final bool isLoading;
  final StatsPeriod period;
  final ChartMetric selectedMetric;
  final MonthlyStats? monthlyStats;
  final List<DailyStatPoint> last7Days;
  final List<WeeklyStatPoint> weeklyStats;
  final DateTime? selectedDate;
  final TodayStats? dateStats;
  final List<AchievementEntry> newAchievements;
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
    this.newAchievements = const [],
    this.error,
  });

  factory StatsState.initial() {
    return const StatsState(
      isLoading: false,
      period: StatsPeriod.monthly,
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
    List<AchievementEntry>? newAchievements,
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
      newAchievements: newAchievements ?? this.newAchievements,
      error: error,
    );
  }
}
