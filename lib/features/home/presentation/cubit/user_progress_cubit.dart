import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/supabase/real_time_subsctiption.dart';
import 'package:furqan/features/user_data/controller/user_data_controller.dart';
import 'package:furqan/features/user_data/models/daily_challenge_model.dart';
import 'package:furqan/features/user_data/models/user_daily_challenge.dart';
import 'package:furqan/core/models/main_models/user_progress.dart';
import 'package:furqan/core/models/external_models/verse_model.dart';
import 'package:furqan/features/home/presentation/models/today_stats.dart';
import 'package:furqan/features/stats/data/utils/helpers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'user_progress_state.dart';

class UserProgressCubit extends Cubit<UserProgresState> {
  UserProgressCubit(this._userDataController, this.prefs)
    : userId = prefs.userId,
      super(UserProgressInitial()) {
    init();
  }

  final UserDataController _userDataController;
  final Prefs prefs;
  final String? userId;
  Timer? _debounceTimer;
  RealtimeChannel? _progressChannel;
  bool _isLoading = false;

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    // Unsubscribe realtime channel if any
    try {
      _progressChannel?.unsubscribe();
    } catch (_) {}
    _progressChannel = null;
    return super.close();
  }

  void init() {
    if (userId == null) {
      emit(const UserProgressError(message: 'User ID is not available'));
      return;
    }
    loadUserProgress();
    initRealtime(userId!);
  }

  String get getuserId => prefs.userId!;

  Future<UserProgress> getUserProgress() async {
    if (userId == null) {
      throw Exception('User ID is not available');
    }
    return await _userDataController.getUserProgress(userId!);
  }

  Future<void> loadUserProgress() async {
    if (_isLoading) return;
    _isLoading = true;
    emit(UserProgressLoading());

    try {
      log('Loading user progress for userId: $userId');

      final userProgress = await _userDataController.getUserProgress(userId!);
      log("UserProgress Loaded: $userProgress");

      final dailyChallengesRaw = await _userDataController.getDailyChallenges();
      log("Daily Challenges Raw: ${dailyChallengesRaw[0].description}");
      final todayChallenges = dailyChallengesRaw.cast<DailyChallengeModel>();

      // Fetch today's user challenges (automatically created if don't exist)
      final todayUserChallenges = await _userDataController
          .getTodayUserChallenges(userId!);
      log(
        "📊 Today's user challenges loaded: ${todayUserChallenges?.challenges.length ?? 0} challenges",
      );

      emit(
        UserProgressLoaded(
          userProgress: userProgress,
          todayChallenges: todayChallenges,
          todayUserChallenges: todayUserChallenges,
        ),
      );
    } catch (e, stack) {
      log('Error in loadUserProgress: $e', error: e, stackTrace: stack);
      emit(UserProgressError(message: 'Failed to load user progress: $e'));
      throw Exception('Failed to load user progress: $e');
    } finally {
      _isLoading = false;
    }
  }

  void initRealtime(String userId) {
    _progressChannel = RealTimeSubscription.subscribeToUserProgress(
      userId: userId,
      onUpdate: (newData) {
        final currentState = state;

        final updatedProgress = UserProgress.fromJson(newData);

        if (currentState is UserProgressLoaded) {
          emit(
            UserProgressLoaded(
              userProgress: updatedProgress,
              todayChallenges: currentState.todayChallenges,
              todayUserChallenges: currentState.todayUserChallenges,
            ),
          );
        }
      },
    );
  }

  final Map<String, dynamic> _pendingUpdates = {};

  Future<void> updateUserData(Map<String, dynamic> updates) async {
    if (userId == null) return;

    // Merge new updates into pending updates
    _pendingUpdates.addAll(updates);

    // Cancel any pending update
    _debounceTimer?.cancel();

    // Start a new timer - will wait 500ms before executing
    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      // This code only runs after 500ms of no new updates
      try {
        if (state is! UserProgressLoaded) return;
        final currentState = state as UserProgressLoaded;

        // Create a copy of pending updates to process
        final updatesToProcess = Map<String, dynamic>.from(_pendingUpdates);
        _pendingUpdates.clear();

        // Calculate weekly stats updates
        final current = currentState.userProgress;
        final todayKey = getTodayKey(); // Need to import helpers.dart

        // Calculate deltas
        int hassanatDelta = 0;
        if (updatesToProcess.containsKey('total_hassanat')) {
          final newTotal = (updatesToProcess['total_hassanat'] as num).toInt();
          hassanatDelta = newTotal - current.totalHassanat;
        }

        int minutesDelta = 0;
        if (updatesToProcess.containsKey('reading_minutes')) {
          final newTotal = (updatesToProcess['reading_minutes'] as num).toInt();
          minutesDelta = newTotal - current.readingMinutes;
        }

        int surahsDelta = 0;
        if (updatesToProcess.containsKey('surahs_read')) {
          final newTotal = (updatesToProcess['surahs_read'] as num).toInt();
          surahsDelta = newTotal - current.surahsRead;
        }

        Map<String, TodayStats>? newWeeklyHassanatObjects;

        // Update Weekly Hassanat
        if (hassanatDelta != 0 || minutesDelta != 0 || surahsDelta != 0) {
          final currentWeekly = Map<String, TodayStats>.from(
            current.weeklyHassanat,
          );
          final todayStats =
              currentWeekly[todayKey] ??
              TodayStats(
                hassanat: 0,
                readingTimeMinutes: 0,
                surahsCompleted: 0,
                dailyChallengesCompleted: 0,
              );

          final newTodayStats = TodayStats(
            hassanat: todayStats.hassanat + hassanatDelta,
            readingTimeMinutes: todayStats.readingTimeMinutes + minutesDelta,
            surahsCompleted: todayStats.surahsCompleted + surahsDelta,
            dailyChallengesCompleted: todayStats.dailyChallengesCompleted,
          );

          currentWeekly[todayKey] = newTodayStats;
          newWeeklyHassanatObjects = currentWeekly;

          // Add to updates so it gets saved
          // We need to convert the whole map to JSON for Supabase
          updatesToProcess['weekly_hassanat'] = currentWeekly.map(
            (k, v) => MapEntry(k, v.toJson()),
          );
        }

        // Prepare updates for State (needs Objects)
        final updatesForState = Map<String, dynamic>.from(updatesToProcess);
        if (newWeeklyHassanatObjects != null) {
          updatesForState['weekly_hassanat'] = newWeeklyHassanatObjects;
        }

        // Optimistically update the state
        final updatedUser = _getUpdatedUserProgress(
          currentState.userProgress,
          updatesForState,
        );
        emit(
          UserProgressLoaded(
            userProgress: updatedUser,
            todayChallenges: currentState.todayChallenges,
            todayUserChallenges: currentState.todayUserChallenges,
          ),
        );

        // Perform the actual update
        await _userDataController.updateUserProgress(userId!, updatesToProcess);
      } catch (e, stack) {
        log('Error updating user data: $e', error: e, stackTrace: stack);
        // Don't emit error to preserve UI state
      }
    });
  }

  UserProgress _getUpdatedUserProgress(
    UserProgress current,
    Map<String, dynamic> updates,
  ) {
    return current.copyWith(
      totalHassanat: updates['total_hassanat'] ?? current.totalHassanat,
      surahsRead: updates['surahs_read'] ?? current.surahsRead,
      readingMinutes: updates['reading_minutes'] ?? current.readingMinutes,
      duasRecited: updates['duas_recited'] ?? current.duasRecited,
      zikrCount: updates['zikr_count'] ?? current.zikrCount,
      ayahsRead: updates['ayahs_read'] ?? current.ayahsRead,
      currentStreak: updates['current_streak'] ?? current.currentStreak,
      bestStreak: updates['best_streak'] ?? current.bestStreak,
      dailyChallenges: updates['daily_challenges'] ?? current.dailyChallenges,
      surahsReadIds: updates['surahs_read_ids'] ?? current.surahsReadIds,
      likedAyahs: updates['liked_ayahs'] ?? current.likedAyahs,
      weeklyHassanat: updates['weekly_hassanat'] ?? current.weeklyHassanat,
      updatedAt: DateTime.now(),
    );
  }

  // TODO: Update to use UserMetadata service
  // This method should now update the user_metadata table instead of user_progress
  Future<void> updateProfileInfo({
    String? name,
    String? email,
    String? bio,
  }) async {
    // TODO: Implement with UserMetadataService
    // For now, just update prefs
    if (name != null) {
      await prefs.saveUserName(name);
    }
    if (email != null) {
      await prefs.saveUserEmail(email);
    }
    if (bio != null) {
      await prefs.saveUserBio(bio);
    }
  }

  void toggleAyahLike(VerseModel verse) {
    final currentState = state;

    if (currentState is! UserProgressLoaded) return;

    final progress = currentState.userProgress;

    // Create a deep copy of the current likedAyahs map
    final newLikes = Map<String, dynamic>.from(progress.likedAyahs);
    final surahKey = verse.surahNo.toString();

    // Get the current surah data or initialize it
    final surahData = Map<String, dynamic>.from(newLikes[surahKey] ?? {});

    // Get the list of liked ayahs for this surah
    final likedAyahsList = List<dynamic>.from(surahData['liked_ayahs'] ?? []);

    // Check if the ayah is already liked
    final existingIndex = likedAyahsList.indexWhere(
      (v) => v['ayahNo'] == verse.ayahNo,
    );

    if (existingIndex != -1) {
      // Unlike: Remove the ayah
      likedAyahsList.removeAt(existingIndex);
    } else {
      // Like: Add the ayah
      likedAyahsList.add(verse.toJson());
    }

    // Update the surah data
    surahData['liked_ayahs'] = likedAyahsList;
    surahData['liked_at'] = DateTime.now().toIso8601String();

    // Update the main map
    if (likedAyahsList.isEmpty) {
      newLikes.remove(surahKey);
    } else {
      newLikes[surahKey] = surahData;
    }

    // Optimistically update the state
    final newProgress = progress.copyWith(likedAyahs: newLikes);

    emit(
      UserProgressLoaded(
        userProgress: newProgress,
        todayChallenges: currentState.todayChallenges,
        todayUserChallenges: currentState.todayUserChallenges,
      ),
    );

    // Send update to Supabase
    updateUserData({'liked_ayahs': newLikes});
  }

  Future<List<DailyChallengeModel>> getDailyChallenges() async {
    return await _userDataController.getDailyChallenges();
  }

  // New method to update challenge progress with new schema
  Future<void> updateChallengeProgress(
    int challengeId,
    int newCompleted,
  ) async {
    try {
      final curState = state;
      if (curState is! UserProgressLoaded ||
          curState.todayUserChallenges == null) {
        log('Cannot update challenge: no challenges loaded');
        return;
      }

      // Create updated challenges list with new progress
      final updatedChallenges = curState.todayUserChallenges!.challenges.map((
        challengeProgress,
      ) {
        if (challengeProgress.challengeId == challengeId) {
          // Update this specific challenge
          return ChallengeProgress(
            challengeId: challengeProgress.challengeId,
            completed: newCompleted,
            challenge: challengeProgress.challenge,
          );
        }
        return challengeProgress;
      }).toList();

      // Create updated UserDailyChallenge with new challenges list
      final updatedUserChallenges = UserDailyChallenge(
        id: curState.todayUserChallenges!.id,
        userId: curState.todayUserChallenges!.userId,
        date: curState.todayUserChallenges!.date,
        challenges: updatedChallenges,
        createdAt: curState.todayUserChallenges!.createdAt,
        updatedAt: DateTime.now(),
      );

      // Emit updated state immediately (optimistic update)
      emit(
        UserProgressLoaded(
          userProgress: curState.userProgress,
          todayChallenges: curState.todayChallenges,
          todayUserChallenges: updatedUserChallenges,
        ),
      );

      log('✅ Optimistically updated challenge $challengeId to $newCompleted');

      // Update in Supabase in the background
      await _userDataController.updateChallengeProgress(
        curState.todayUserChallenges!.id,
        challengeId,
        newCompleted,
      );

      log('✅ Database updated successfully');
    } catch (e, stack) {
      log(
        '❌ Error updating challenge progress: $e',
        error: e,
        stackTrace: stack,
      );

      // On error, reload to get correct state from server
      log('⚠️ Reloading data due to error...');
      await loadUserData();
    }
  }

  Future<void> loadUserData() async {
    await loadUserProgress();
  }

  // TODO: Update to use UserMetadata service
  // Profile image is now in user_metadata table
  Future<void> uploadProfileImage(File imageFile) async {
    if (userId == null) return;
    try {
      final imageUrl = await _userDataController.uploadProfileImage(
        userId!,
        imageFile,
      );

      // TODO: Update user_metadata table with new profile image
      // For now, just update prefs
      await prefs.savePhoto(imageUrl);

      // Note: State management for profile image should be handled by UserMetadataService
    } catch (e) {
      log('Error uploading profile image: $e');
    }
  }

  // TODO: These methods should now use UserSettings service
  // Settings are now in user_settings table

  Future<void> toggleShowTranslation(bool value) async {
    // TODO: Update user_settings table
    await prefs.saveShowTranslation(value);
  }

  Future<void> updateFontSize(String value) async {
    // TODO: Update user_settings table
    // For now, just update prefs if needed
  }

  Future<void> updateArabicFont(String value) async {
    // TODO: Update user_settings table
    // For now, just update prefs if needed
  }

  Future<void> updateReciter(String value) async {
    // TODO: Update user_settings table
    await prefs.saveReadingModeDefaultReciter(int.tryParse(value) ?? 1);
  }

  Future<void> toggleAutoPlay(bool value) async {
    // TODO: Update user_settings table
    await prefs.saveAutoPlay(value);
  }

  Future<void> updateNotifications({
    bool? prayer,
    bool? reading,
    bool? challenges,
  }) async {
    // TODO: Update user_settings table
    if (prayer != null) {
      await prefs.saveNotificationsPrayer(prayer);
    }
    if (reading != null) {
      await prefs.saveNotificationsReading(reading);
    }
    if (challenges != null) {
      await prefs.saveNotificationsChallenges(challenges);
    }
  }

  void incrementStats({
    int hasanat = 0,
    int zikr = 0,
    int duas = 0,
    int readingMinutes = 0,
  }) {
    if (state is! UserProgressLoaded) return;
    final currentState = state as UserProgressLoaded;

    final currentHasanat =
        _pendingUpdates['total_hassanat'] ??
        currentState.userProgress.totalHassanat;
    final currentZikr =
        _pendingUpdates['zikr_count'] ?? currentState.userProgress.zikrCount;
    final currentDuas =
        _pendingUpdates['duas_recited'] ??
        currentState.userProgress.duasRecited;
    final currentReading =
        _pendingUpdates['reading_minutes'] ??
        currentState.userProgress.readingMinutes;

    final updates = <String, dynamic>{};

    if (hasanat != 0) {
      updates['total_hassanat'] = currentHasanat + hasanat;
    }
    if (zikr != 0) {
      updates['zikr_count'] = currentZikr + zikr;
    }
    if (duas != 0) {
      updates['duas_recited'] = currentDuas + duas;
    }
    if (readingMinutes != 0) {
      updates['reading_minutes'] = currentReading + readingMinutes;
    }

    if (updates.isNotEmpty) {
      updateUserData(updates);
    }
  }
}
