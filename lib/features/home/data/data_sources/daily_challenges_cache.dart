import 'dart:convert';

import 'package:furqan/features/home/domain/entities/daily_challenge_progress.dart';
import 'package:furqan/features/home/domain/entities/daily_challenge_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cache keys for daily challenges
class DailyChallengesCacheKeys {
  static const String cachedDate = 'daily_challenges_cached_date';
  static const String cachedData = 'daily_challenges_cached_data';
}

/// Abstract interface for daily challenges cache
abstract class DailyChallengesCache {
  /// Get cached challenges if they exist and are from today
  Future<List<DailyChallengeView>?> getCachedChallenges();

  /// Cache the challenges with today's date
  Future<void> cacheChallenges(List<DailyChallengeView> challenges);

  /// Clear the cache (useful for force refresh)
  Future<void> clearCache();

  /// Update a single challenge's progress in cache
  Future<void> updateChallengeProgress(int challengeId, int newProgress);
}

/// Implementation of daily challenges cache using SharedPreferences
class DailyChallengesCacheImpl implements DailyChallengesCache {
  final SharedPreferences _prefs;

  DailyChallengesCacheImpl(this._prefs);

  /// Get today's date as a string (YYYY-MM-DD format)
  String _getTodayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  Future<List<DailyChallengeView>?> getCachedChallenges() async {
    final cachedDate = _prefs.getString(DailyChallengesCacheKeys.cachedDate);
    final todayString = _getTodayString();

    // If cached date doesn't match today, return null (cache miss)
    if (cachedDate != todayString) {
      return null;
    }

    // Get cached data
    final cachedDataString = _prefs.getString(
      DailyChallengesCacheKeys.cachedData,
    );
    if (cachedDataString == null) {
      return null;
    }

    try {
      final List<dynamic> jsonList = jsonDecode(cachedDataString);
      return jsonList
          .map((e) => DailyChallengeView.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // If parsing fails, clear cache and return null
      await clearCache();
      return null;
    }
  }

  @override
  Future<void> cacheChallenges(List<DailyChallengeView> challenges) async {
    final todayString = _getTodayString();
    final jsonList = challenges.map((c) => c.toJson()).toList();
    final jsonString = jsonEncode(jsonList);

    await _prefs.setString(DailyChallengesCacheKeys.cachedDate, todayString);
    await _prefs.setString(DailyChallengesCacheKeys.cachedData, jsonString);
  }

  @override
  Future<void> clearCache() async {
    await _prefs.remove(DailyChallengesCacheKeys.cachedDate);
    await _prefs.remove(DailyChallengesCacheKeys.cachedData);
  }

  @override
  Future<void> updateChallengeProgress(int challengeId, int newProgress) async {
    final cachedChallenges = await getCachedChallenges();
    if (cachedChallenges == null) return;

    final updatedChallenges = cachedChallenges.map((c) {
      if (c.meta.id == challengeId) {
        return DailyChallengeView(
          meta: c.meta,
          progress: DailyChallengeProgress(
            challengeId: c.progress.challengeId,
            progress: newProgress,
            target: c.progress.target,
          ),
        );
      }
      return c;
    }).toList();

    await cacheChallenges(updatedChallenges);
  }
}
