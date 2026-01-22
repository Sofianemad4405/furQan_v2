import 'package:furqan/features/stats/data/models/monthly_stats.dart';
import 'package:furqan/features/stats/data/models/weekly_stats.dart';
import 'package:furqan/features/home/data/models/today_stats.dart';

abstract class StatsRepository {
  Future<MonthlyStats> getMonthlyStats();
  Future<List<DailyStatPoint>> getLast7DaysStats();
  Future<List<WeeklyStatPoint>> getMonthlyWeeklyStats();
  Future<TodayStats> getStatsByDate(DateTime date);
}
