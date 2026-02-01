import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/services/widget_sync_service.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_state.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_state.dart';
import 'package:easy_localization/easy_localization.dart';

class WidgetSyncManager {
  static StreamSubscription? _progressSub;
  static StreamSubscription? _prayerSub;
  static StreamSubscription? _homeSub;

  static void initialize(BuildContext context) {
    try {
      _progressSub?.cancel();
      _prayerSub?.cancel();

      final userProgressCubit = context.read<UserProgressCubit>();
      final prayerTimesCubit = context.read<PrayerTimesCubit>();
      final homeCubit = context.read<HomeCubit>();

      _progressSub = userProgressCubit.stream.listen((state) {
        _triggerSync(state, prayerTimesCubit.state);
      }, onError: (e) => debugPrint('WidgetSyncManager Progress Error: $e'));

      _prayerSub = prayerTimesCubit.stream.listen((state) {
        _triggerSync(userProgressCubit.state, state);
      }, onError: (e) => debugPrint('WidgetSyncManager Prayer Error: $e'));

      _homeSub = homeCubit.stream.listen((state) {
        _syncChallenges(state, context.locale.languageCode == 'ar');
      }, onError: (e) => debugPrint('WidgetSyncManager Home Error: $e'));

      // Initial sync
      _triggerSync(userProgressCubit.state, prayerTimesCubit.state);
      _syncChallenges(homeCubit.state, context.locale.languageCode == 'ar');
    } catch (e) {
      debugPrint('WidgetSyncManager Initialization Error: $e');
    }
  }

  /// Force a sync - call this after prayer times are successfully loaded
  static void forceSync(BuildContext context) {
    try {
      final userProgressCubit = context.read<UserProgressCubit>();
      final prayerTimesCubit = context.read<PrayerTimesCubit>();
      final homeCubit = context.read<HomeCubit>();

      _triggerSync(userProgressCubit.state, prayerTimesCubit.state);
      _syncChallenges(homeCubit.state, context.locale.languageCode == 'ar');
    } catch (e) {
      debugPrint('WidgetSyncManager Force Sync Error: $e');
    }
  }

  static void _triggerSync(
    UserProgressState progressState,
    PrayerTimesState prayerState,
  ) {
    try {
      if (progressState.isLoading) return;

      final progress = progressState.progress;
      if (progress == null) return;

      String nextPrayerName = "---";
      String nextPrayerTime = "--:--";
      int nextPrayerIndex = 0;
      List<String> allPrayerTimes = [
        "--:--",
        "--:--",
        "--:--",
        "--:--",
        "--:--",
      ];

      if (prayerState is PrayerTimesLoaded) {
        final timings = prayerState.prayerResponseEntity.timings;
        final now = DateTime.now();
        final currentMinutes = now.hour * 60 + now.minute;

        allPrayerTimes = [
          timings.fajr,
          timings.dhuhr,
          timings.asr,
          timings.maghrib,
          timings.isha,
        ];

        final prayerNames = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

        bool found = false;
        for (int i = 0; i < allPrayerTimes.length; i++) {
          try {
            final parts = allPrayerTimes[i].split(':');
            final m = int.parse(parts[0]) * 60 + int.parse(parts[1]);
            if (m > currentMinutes) {
              nextPrayerName = prayerNames[i];
              nextPrayerTime = allPrayerTimes[i];
              nextPrayerIndex = i;
              found = true;
              break;
            }
          } catch (_) {}
        }

        if (!found) {
          nextPrayerName = "Fajr";
          nextPrayerTime = timings.fajr;
          nextPrayerIndex = 0;
        }
      }

      final dailyGoal = 50.0;
      final dailyProgress =
          (progress.totalAyahsRead % dailyGoal.toInt()) / dailyGoal;

      WidgetSyncService.syncWidgetData(
        nextPrayerName: nextPrayerName,
        nextPrayerTime: nextPrayerTime,
        nextPrayerIndex: nextPrayerIndex,
        allPrayerTimes: allPrayerTimes,
        dailyProgress: dailyProgress,
        dhikrCount: progress.duasAndAzkar,
        readingStatus: "${progress.totalAyahsRead} Ayahs",
        streakDays: progress.currentStreak,
      );
    } catch (e) {
      debugPrint('WidgetSyncManager Trigger Error: $e');
    }
  }

  static void _syncChallenges(HomeState state, bool isArabic) {
    try {
      if (state.isLoading) return;
      final challenges = state.dailyChallenges;
      if (challenges.isEmpty) return;

      int completedCount = 0;
      for (var c in challenges) {
        if (c.progress.isCompleted) completedCount++;
      }

      // We only show first 3 challenges in the widget
      final c1 = challenges.length > 0 ? challenges[0] : null;
      final c2 = challenges.length > 1 ? challenges[1] : null;
      final c3 = challenges.length > 2 ? challenges[2] : null;

      WidgetSyncService.syncChallengesData(
        challenge1Title: c1?.meta.localizedTitle(isArabic) ?? "---",
        challenge1Progress:
            "${c1?.progress.progress ?? 0}/${c1?.progress.target ?? 0}",
        challenge1Complete: c1?.progress.isCompleted ?? false,
        challenge2Title: c2?.meta.localizedTitle(isArabic) ?? "---",
        challenge2Progress:
            "${c2?.progress.progress ?? 0}/${c2?.progress.target ?? 0}",
        challenge2Complete: c2?.progress.isCompleted ?? false,
        challenge3Title: c3?.meta.localizedTitle(isArabic) ?? "---",
        challenge3Progress:
            "${c3?.progress.progress ?? 0}/${c3?.progress.target ?? 0}",
        challenge3Complete: c3?.progress.isCompleted ?? false,
        completedCount: completedCount,
      );
    } catch (e) {
      debugPrint('WidgetSyncManager Challenges Error: $e');
    }
  }

  static void dispose() {
    _progressSub?.cancel();
    _prayerSub?.cancel();
    _homeSub?.cancel();
  }
}
