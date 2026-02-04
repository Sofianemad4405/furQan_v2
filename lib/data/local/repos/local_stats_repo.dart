import 'dart:developer';
import 'package:furqan/features/stats/data/models/monthly_stats.dart';
import 'package:furqan/features/stats/data/models/weekly_stats.dart';
import 'package:furqan/features/stats/domain/repo/stats_repo.dart';
import 'package:furqan/features/home/data/models/today_stats.dart';
import '../databases/app_data_base.dart';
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
      final Set<int> monthlySurahsIds = {};
      final Set<int> monthlyChallengesIds = {};

      for (final e in dailyEntries) {
        monthlyChallengesIds.addAll(e.completedChallengesIds);
        monthlySurahsIds.addAll(e.surahsReadIds);
      }

      // Use cumulative lifetime stats from progress, not monthly data
      return MonthlyStats(
        totalAyahsRead: totalAyahsRead,
        totalReadingMinutes: progress.readingTime.toInt(),
        surahsCompleted: progress.surahsReadIds.length, // Cumulative unique surahs
        currentStreak: progress.currentStreak,
        longestStreak: progress.bestStreak,
        quranProgress: ((progress.surahsReadIds.length / 114) * 100).toInt(),
        dailyChallengesCompleted: progress.challengesCompleted, // Cumulative challenges
        totalDailyChallenges: dailyEntries.length * 3,
        duasRecited: progress.duasAndAzkar,
        azkarDone: progress.duasAndAzkar,
        listeningMinutes: progress.listeningMinutes.toInt(),
        ahadithRead: progress.ahadithRead,
        surahsCompletedIds: progress.surahsReadIds.toList(), // Cumulative list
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

        int ayahsCount = 0;
        entry?.ayahsRead.forEach((_, list) {
          ayahsCount += list.length;
        });

        points.add(
          DailyStatPoint(
            date: date,
            label: dayLabels[date.weekday % 7],
            ayahsRead: ayahsCount,
            surahsCompleted: entry?.surahsReadIds.length ?? 0,
            listeningMinutes: entry?.listeningMinutes.toInt() ?? 0,
            readingMinutes: entry?.readingTime.toInt() ?? 0,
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
    try {
      final entries = await _dailyProgressDao.getCurrentMonthStats(_userId);
      
      if (entries.isEmpty) {
        return [];
      }
      
      // Group entries by week of the month
      final now = DateTime.now();
      final firstDayOfMonth = DateTime(now.year, now.month, 1);
      
      // Create 4-5 weeks depending on the month
      final Map<int, List<UserDailyProgressEntry>> weekGroups = {};
      
      for (final entry in entries) {
        // Calculate which week this entry belongs to (0-indexed)
        final dayOfMonth = entry.day.day;
        final weekIndex = ((dayOfMonth - 1) / 7).floor();
        
        if (!weekGroups.containsKey(weekIndex)) {
          weekGroups[weekIndex] = [];
        }
        weekGroups[weekIndex]!.add(entry);
      }
      
      // Convert grouped entries to WeeklyStatPoint
      final List<WeeklyStatPoint> points = [];
      
      for (int weekIndex = 0; weekIndex < 5; weekIndex++) {
        final weekStart = firstDayOfMonth.add(Duration(days: weekIndex * 7));
        if (weekStart.month != now.month) break; // Stop if we've gone past the month
        
        final weekEntries = weekGroups[weekIndex] ?? [];
        
        int totalReadingMinutes = 0;
        int totalListeningMinutes = 0;
        int totalAyahsRead = 0;
        Set<int> surahsSet = {};
        
        for (final entry in weekEntries) {
          totalReadingMinutes += entry.readingTime.toInt();
          totalListeningMinutes += entry.listeningMinutes.toInt();
          surahsSet.addAll(entry.surahsReadIds);
          
          // Count ayahs from the map
          entry.ayahsRead.forEach((_, ayahList) {
            totalAyahsRead += ayahList.length;
          });
        }
        
        points.add(WeeklyStatPoint(
          weekStart: weekStart,
          ayahsRead: totalAyahsRead,
          surahsCompleted: surahsSet.length,
          listeningMinutes: totalListeningMinutes,
          readingMinutes: totalReadingMinutes,
        ));
      }
      
      return points;
    } catch (e) {
      log('🔴 Error getting monthly weekly stats: $e');
      return [];
    }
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
        readingTimeMinutes: 0.0,
        ayahsCompleted: 0,
        listeningMinutes: 0,
        dailyChallengesCompleted: 0,
      );
    }
  }
}
