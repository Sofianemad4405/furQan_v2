import 'package:furqan/features/stats/domain/entities/monthly_stats.dart';
import 'package:furqan/features/stats/domain/entities/weekly_stats.dart';
import 'package:furqan/features/home/domain/entities/today_stats.dart';

abstract class StatsRepository {
  Future<MonthlyStats> getMonthlyStats();
  Future<List<DailyStatPoint>> getLast7DaysStats();
  Future<List<WeeklyStatPoint>> getMonthlyWeeklyStats();
  Future<TodayStats> getStatsByDate(DateTime date);
}
