import 'dart:developer';

import 'package:furqan/core/dumb/stats/data/models/monthly_stats.dart';
import 'package:furqan/core/dumb/stats/data/models/weekly_stats.dart';
import 'package:furqan/core/dumb/stats/domain/repo/stats_repo.dart';
import 'package:furqan/features/home/presentation/models/today_stats.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StatsRepositoryImpl implements StatsRepository {
  final SupabaseClient _supabase;

  StatsRepositoryImpl(this._supabase);

  @override
  Future<MonthlyStats> getMonthlyStats() async {
    try {
      log("🔵 [getMonthlyStats] Calling RPC...");
      final res = await _supabase.rpc('get_monthly_stats');
      final list = res as List;

      log("🔵 [getMonthlyStats] Response: $list");

      // Return empty stats if no data (don't use mock data)
      if (list.isEmpty) {
        log("🟠 [getMonthlyStats] No data returned, using empty stats");
        return MonthlyStats.empty();
      }

      final data = list.first as Map<String, dynamic>;
      log("🟢 [getMonthlyStats] Parsed data: $data");
      return MonthlyStats.fromJson(data);
    } on Exception catch (e) {
      log("🔴 [getMonthlyStats] Error: $e");
      rethrow; // Don't hide the error
    }
  }

  // MonthlyStats _getMockMonthlyStats() {
  //   return MonthlyStats(
  //     totalHassanat: 1240,
  //     totalAyahsRead: 350,
  //     totalReadingMinutes: 252, // 4.2 hours
  //     surahsCompleted: 12,
  //     currentStreak: 7,
  //     longestStreak: 15,
  //     quranProgress: 15,
  //     dailyChallengesCompleted: 18,
  //     totalDailyChallenges: 30,
  //     duasRecited: 45,
  //     azkarDone: 1200,
  //     listeningMinutes: 0,
  //   );
  // }

  @override
  Future<List<DailyStatPoint>> getLast7DaysStats() async {
    try {
      final res = await _supabase.rpc('get_last_7_days_stats');

      final list = res as List;
      log("de el list last 7 $list");

      // Return mock data if empty
      if (list.isEmpty) {
        return _getMockLast7DaysStats();
      }

      return list
          .map((e) => DailyStatPoint.fromJson(e as Map<String, dynamic>))
          .toList();
    } on Exception catch (e) {
      log(e.toString());
      return _getMockLast7DaysStats();
    }
  }

  List<DailyStatPoint> _getMockLast7DaysStats() {
    final now = DateTime.now();
    return List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      final hassanat = [150, 220, 180, 280, 190, 310, 240][index];
      return DailyStatPoint(
        date: date,
        value: hassanat.toDouble(),
        label: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][index],
        hassanat: hassanat,
      );
    });
  }

  @override
  Future<List<WeeklyStatPoint>> getMonthlyWeeklyStats() async {
    try {
      final res = await _supabase.rpc('get_monthly_weekly_stats');

      final list = res as List;
      log("de el list monthly $list");

      // Return mock data if empty
      if (list.isEmpty) {
        return _getMockWeeklyStats();
      }

      return list
          .map((e) => WeeklyStatPoint.fromJson(e as Map<String, dynamic>))
          .toList();
    } on Exception catch (e) {
      log(e.toString());
      return _getMockWeeklyStats();
    }
  }

  List<WeeklyStatPoint> _getMockWeeklyStats() {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);

    return List.generate(4, (index) {
      final weekStart = firstDayOfMonth.add(Duration(days: index * 7));
      final hassanat = [420, 560, 380, 610][index];
      return WeeklyStatPoint(
        weekStart: weekStart,
        hassanat: hassanat,
        readingMinutes: hassanat ~/ 2,
        ayahsRead: 20 + (index * 10),
      );
    });
  }

  @override
  Future<TodayStats> getStatsByDate(DateTime day) async {
    try {
      final res = await _supabase.rpc(
        'get_stats_by_date',
        params: {'p_day': day.toIso8601String().substring(0, 10)},
      );

      final list = res as List;

      // Return empty stats if no data for this date
      if (list.isEmpty) {
        log(
          '🟠 [getStatsByDate] No data for date ${day.toIso8601String().substring(0, 10)}',
        );
        return TodayStats(
          hassanat: 0,
          readingTimeMinutes: 0,
          ayahsCompleted: 0,
          listeningMinutes: 0,
          dailyChallengesCompleted: 0,
        );
      }

      final data = list.first as Map<String, dynamic>;
      return TodayStats.fromJson(data);
    } on Exception catch (e) {
      log('🔴 [getStatsByDate] Error: $e');
      return TodayStats(
        hassanat: 0,
        readingTimeMinutes: 0,
        ayahsCompleted: 0,
        listeningMinutes: 0,
        dailyChallengesCompleted: 0,
      );
    }
  }
}
