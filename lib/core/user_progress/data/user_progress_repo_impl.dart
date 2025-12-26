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
        .single();

    return UserProgress.fromJson(response);
  }
}
