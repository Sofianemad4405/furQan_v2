import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/services/widget_sync_service.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_state.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/presentation/cubit/prayer_times_cubit.dart';

class WidgetSyncManager {
  static StreamSubscription? _progressSub;
  static StreamSubscription? _prayerSub;

  static void initialize(BuildContext context) {
    try {
      _progressSub?.cancel();
      _prayerSub?.cancel();

      final userProgressCubit = context.read<UserProgressCubit>();
      final prayerTimesCubit = context.read<PrayerTimesCubit>();

      _progressSub = userProgressCubit.stream.listen((state) {
        _triggerSync(state, prayerTimesCubit.state);
      }, onError: (e) => debugPrint('WidgetSyncManager Progress Error: $e'));

      _prayerSub = prayerTimesCubit.stream.listen((state) {
        _triggerSync(userProgressCubit.state, state);
      }, onError: (e) => debugPrint('WidgetSyncManager Prayer Error: $e'));

      // Initial sync
      _triggerSync(userProgressCubit.state, prayerTimesCubit.state);
    } catch (e) {
      debugPrint('WidgetSyncManager Initialization Error: $e');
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

      if (prayerState is PrayerTimesLoaded) {
        final timings = prayerState.prayerResponseEntity.timings;
        final now = DateTime.now();
        final currentMinutes = now.hour * 60 + now.minute;

        final prayerList = [
          {'name': 'Fajr', 'time': timings.fajr},
          {'name': 'Dhuhr', 'time': timings.dhuhr},
          {'name': 'Asr', 'time': timings.asr},
          {'name': 'Maghrib', 'time': timings.maghrib},
          {'name': 'Isha', 'time': timings.isha},
        ];

        for (var p in prayerList) {
          try {
            final parts = p['time']!.split(':');
            final m = int.parse(parts[0]) * 60 + int.parse(parts[1]);
            if (m > currentMinutes) {
              nextPrayerName = p['name']!;
              nextPrayerTime = p['time']!;
              break;
            }
          } catch (_) {}
        }

        if (nextPrayerName == "---") {
          nextPrayerName = "Fajr";
          nextPrayerTime = timings.fajr;
        }
      }

      final dailyGoal = 50.0;
      final dailyProgress =
          (progress.totalAyahsRead % dailyGoal.toInt()) / dailyGoal;

      WidgetSyncService.syncWidgetData(
        nextPrayerName: nextPrayerName,
        nextPrayerTime: nextPrayerTime,
        dailyProgress: dailyProgress,
        dhikrCount: progress.duasAndAzkar,
        readingStatus: "${progress.totalAyahsRead} Ayahs",
        streakDays: progress.currentStreak,
      );
    } catch (e) {
      debugPrint('WidgetSyncManager Trigger Error: $e');
    }
  }

  static void dispose() {
    _progressSub?.cancel();
    _prayerSub?.cancel();
  }
}
