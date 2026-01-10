import 'dart:developer';
import 'package:furqan/core/dumb/stats/data/models/monthly_stats.dart';
import 'package:furqan/core/dumb/stats/data/models/weekly_stats.dart';
import 'package:furqan/core/dumb/stats/domain/repo/stats_repo.dart';
import 'package:furqan/features/home/presentation/models/today_stats.dart';
import '../databases/daos/user_progress_dao.dart';
import '../databases/daos/user_daily_progress_dao.dart';

class LocalStatsRepository implements StatsRepository {
  final UserProgressDao _userProgressDao;
  final UserDailyProgressDao _dailyProgressDao;
  final String _userId;

  LocalStatsRepository(
    this._userProgressDao,
    this._dailyProgressDao,
    this._userId,
  );

  @override
  Future<MonthlyStats> getMonthlyStats() async {
    try {
      final progress = await _userProgressDao.getOrCreateProgress(_userId);

      int totalAyahsRead = 0;
      progress.ayahsRead.forEach((_, list) {
        totalAyahsRead += list.length;
      });

      final dailyEntries = await _dailyProgressDao.getMonthlyStats(
        _userId,
        DateTime.now(),
      );
      int monthlyChallengesCompleted = 0;
      final Set<int> monthlySurahsIds = {};
      final Set<int> monthlyChallengesIds = {};

      for (final e in dailyEntries) {
        monthlyChallengesCompleted += e.dailyChallengesCompleted;
        monthlyChallengesIds.addAll(e.completedChallengesIds);
        monthlySurahsIds.addAll(e.surahsReadIds);
      }

      return MonthlyStats(
        totalHassanat: progress.totalHassanat,
        totalAyahsRead: totalAyahsRead,
        totalReadingMinutes: progress.readingTime.toInt(),
        surahsCompleted: monthlySurahsIds.length,
        currentStreak: progress.currentStreak,
        longestStreak: progress.bestStreak,
        quranProgress: ((progress.surahsReadIds.length / 114) * 100).toInt(),
        dailyChallengesCompleted: monthlyChallengesCompleted,
        totalDailyChallenges: dailyEntries.length * 3,
        duasRecited: progress.duasAndAzkar,
        azkarDone: progress.duasAndAzkar,
        listeningMinutes: progress.listeningMinutes.toInt(),
        surahsCompletedIds: monthlySurahsIds.toList(),
        challengesCompletedIds: monthlyChallengesIds.toList(),
      );
    } catch (e) {
      log('🔴 Error getting monthly stats: $e');
      return MonthlyStats.empty();
    }
  }

  @override
  Future<List<DailyStatPoint>> getLast7DaysStats() async {
    try {
      final entries = await _dailyProgressDao.getLast7DaysStats(_userId);
      final List<DailyStatPoint> points = [];

      final now = DateTime.now();
      final dayLabels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

      for (int i = 6; i >= 0; i--) {
        final date = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(Duration(days: i));
        final entry = entries
            .where(
              (e) =>
                  e.day.year == date.year &&
                  e.day.month == date.month &&
                  e.day.day == date.day,
            )
            .firstOrNull;

        points.add(
          DailyStatPoint(
            date: date,
            value: (entry?.totalHassanat ?? 0).toDouble(),
            label: dayLabels[date.weekday % 7],
            hassanat: entry?.totalHassanat ?? 0,
          ),
        );
      }
      return points;
    } catch (e) {
      log('🔴 Error getting last 7 days stats: $e');
      return [];
    }
  }

  @override
  Future<List<WeeklyStatPoint>> getMonthlyWeeklyStats() async {
    return [];
  }

  @override
  Future<TodayStats> getStatsByDate(DateTime date) async {
    try {
      final entry = await _dailyProgressDao.getDailyProgress(_userId, date);

      int ayahsCompleted = 0;
      entry?.ayahsRead.forEach((_, list) {
        ayahsCompleted += list.length;
      });

      return TodayStats(
        hassanat: entry?.totalHassanat ?? 0,
        readingTimeMinutes: entry?.readingTime ?? 0.0,
        ayahsCompleted: ayahsCompleted,
        listeningMinutes: (entry?.listeningMinutes ?? 0.0).toInt(),
        dailyChallengesCompleted: entry?.dailyChallengesCompleted ?? 0,
        surahsCompletedIds: entry?.surahsReadIds ?? [],
        challengesCompletedIds: entry?.completedChallengesIds ?? [],
      );
    } catch (e) {
      log('🔴 Error getting stats by date: $e');
      return TodayStats(
        hassanat: 0,
        readingTimeMinutes: 0.0,
        ayahsCompleted: 0,
        listeningMinutes: 0,
        dailyChallengesCompleted: 0,
      );
    }
  }
}
