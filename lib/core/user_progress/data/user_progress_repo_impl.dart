import 'dart:developer';

import 'package:furqan/core/models/main_models/user_progress.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserProgressRepositoryImpl implements UserProgressRepository {
  final SupabaseClient _supabase;

  UserProgressRepositoryImpl(this._supabase);

  @override
  Future<UserProgress> getUserProgress() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final response = await _supabase
        .from('user_progress')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    if (response == null) {
      // Return a default progress object if the row doesn't exist yet
      return UserProgress.empty(userId);
    }

    return UserProgress.fromJson(response);
  }

  @override
  Future<void> applyUserActivity({
    required String activityType,
    required ActivityPayload payload,
  }) async {
    final params = {'activity_type': activityType, 'payload': payload.toJson()};
    log(
      '🟡 [UserProgressRepoImpl.applyUserActivity] Calling RPC with params: $params',
    );
    try {
      await _supabase.rpc('apply_user_activity', params: params);
      log(
        '🟢 [UserProgressRepoImpl.applyUserActivity] RPC completed successfully',
      );
    } catch (e) {
      log('🔴 [UserProgressRepoImpl.applyUserActivity] Error: $e');
      rethrow;
    }
  }

  @override
  Stream<UserProgress> watchUserProgress() {
    // For remote repo, we could implement a Realtime stream if needed,
    // but since we are migrating to local, we return an empty stream or use Future.
    return Stream.fromFuture(getUserProgress());
  }
}
