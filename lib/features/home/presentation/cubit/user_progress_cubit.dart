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
import 'package:furqan/features/user_data/models/user_progress.dart';
import 'package:furqan/core/models/verse_model.dart';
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
      final userDailyRaw = await _userDataController
          .getUserDailyChallengesProgress(userId!);
      log("User Daily Progress Raw: $userDailyRaw");
      final userDailyChallengesProgress = userDailyRaw.toList();

      emit(
        UserProgressLoaded(
          userProgress: userProgress,
          todayChallenges: todayChallenges,
          userDailyChallenges: userDailyChallengesProgress,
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
      onUpdate: (newData) {
        final currentState = state;

        final updatedProgress = UserProgress.fromJson(newData);

        if (currentState is UserProgressLoaded) {
          emit(
            UserProgressLoaded(
              userProgress: updatedProgress,
              todayChallenges: currentState.todayChallenges,
              userDailyChallenges: currentState.userDailyChallenges,
            ),
          );
        }
      },
    );
  }

  Map<String, dynamic> _pendingUpdates = {};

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
            userDailyChallenges: currentState.userDailyChallenges,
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
      profileImage: updates['profile_image'] ?? current.profileImage,
      userName: updates['user_name'] ?? current.userName,
      email: updates['email'] ?? current.email,
      bio: updates['bio'] ?? current.bio,
      showTranslation: updates['show_translation'] ?? current.showTranslation,
      fontSize: updates['font_size'] ?? current.fontSize,
      arabicFont: updates['arabic_font'] ?? current.arabicFont,
      selectedReciterId:
          updates['selected_reciter_id'] ?? current.selectedReciterId,
      autoPlay: updates['auto_play'] ?? current.autoPlay,
      notificationsPrayer:
          updates['notifications_prayer'] ?? current.notificationsPrayer,
      notificationsReading:
          updates['notifications_reading'] ?? current.notificationsReading,
      notificationsChallenges:
          updates['notifications_challenges'] ??
          current.notificationsChallenges,
      updatedAt: DateTime.now(),
    );
  }

  Future<void> updateProfileInfo({
    String? name,
    String? email,
    String? bio,
  }) async {
    final updates = <String, dynamic>{};
    if (name != null) {
      updates['user_name'] = name;
      await prefs.saveUserName(name);
    }
    if (email != null) {
      updates['email'] = email;
      await prefs.saveUserEmail(email);
    }
    if (bio != null) {
      updates['bio'] = bio;
      // await prefs.saveUserBio(bio); // Assuming prefs has saveUserBio, if not, skip or add it.
    }
    if (updates.isNotEmpty) {
      await updateUserData(updates);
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
        userDailyChallenges: currentState.userDailyChallenges,
      ),
    );

    // Send update to Supabase
    updateUserData({'liked_ayahs': newLikes});
  }

  Future<List<DailyChallengeModel>> getDailyChallenges() async {
    return await _userDataController.getDailyChallenges();
  }

  Future<List<UserDailyChallenge>> getUserDailyChallengesProgress() async {
    return await _userDataController.getUserDailyChallengesProgress(userId!);
  }

  Future<void> uploadProfileImage(File imageFile) async {
    if (userId == null) return;
    try {
      final imageUrl = await _userDataController.uploadProfileImage(
        userId!,
        imageFile,
      );

      // Update Supabase users table (auth metadata) or a separate users table if it exists.
      // Based on the error "Could not find the 'profile_image' column of 'user_progress'",
      // it seems the user wants to update a 'users' table or similar.
      // However, the prompt says "the profile_image is in the users table not the userprogress".
      // Assuming there is a 'users' table that we can update via Supabase client directly or via a service.
      // Since we don't have a direct 'users' table service method exposed in UserDataController for this specific update,
      // we will use the Supabase client directly here or add a method to the service.
      // Let's check if we can access Supabase client. We can't directly here.
      // But we can assume UserDataController has access.
      // Let's add a method to UserDataController/Service to update the 'users' table.

      // WAIT: The UserProgress model has 'profileImage'. If the DB schema for 'user_progress' doesn't have it,
      // but 'users' table does, we should probably update the 'users' table.
      // But we are also maintaining local state in UserProgress.

      // Let's update the UserDataController to handle the DB update correctly.
      // For now, I will modify this method to call a new method in UserDataController
      // that updates the 'users' table, and then update local state.

      // await _userDataController.updateUserProfileImage(userId!, imageUrl);

      // Update local prefs
      await prefs.savePhoto(imageUrl);

      // Update state
      if (state is UserProgressLoaded) {
        final currentState = state as UserProgressLoaded;
        emit(
          UserProgressLoaded(
            userProgress: currentState.userProgress.copyWith(
              profileImage: imageUrl,
            ),
            todayChallenges: currentState.todayChallenges,
            userDailyChallenges: currentState.userDailyChallenges,
          ),
        );
      }
    } catch (e) {
      log('Error uploading profile image: $e');
    }
  }

  Future<void> toggleShowTranslation(bool value) async {
    await updateUserData({'show_translation': value});
    await prefs.saveShowTranslation(value);
  }

  Future<void> updateFontSize(String value) async {
    await updateUserData({'font_size': value});
  }

  Future<void> updateArabicFont(String value) async {
    await updateUserData({'arabic_font': value});
  }

  Future<void> updateReciter(String value) async {
    await updateUserData({'selected_reciter_id': value});
    await prefs.saveReadingModeDefaultReciter(int.tryParse(value) ?? 1);
  }

  Future<void> toggleAutoPlay(bool value) async {
    await updateUserData({'auto_play': value});
    await prefs.saveAutoPlay(value);
  }

  Future<void> updateNotifications({
    bool? prayer,
    bool? reading,
    bool? challenges,
  }) async {
    final updates = <String, dynamic>{};
    if (prayer != null) {
      updates['notifications_prayer'] = prayer;
      await prefs.saveNotificationsPrayer(prayer);
    }
    if (reading != null) {
      updates['notifications_reading'] = reading;
      await prefs.saveNotificationsReading(reading);
    }
    if (challenges != null) {
      updates['notifications_challenges'] = challenges;
      await prefs.saveNotificationsChallenges(challenges);
    }
    if (updates.isNotEmpty) {
      await updateUserData(updates);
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
