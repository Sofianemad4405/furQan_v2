import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:furqan/core/models/main_models/user_progress.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'user_progress_state.dart';

class UserProgressCubit extends Cubit<UserProgressState> {
  UserProgressCubit(this._repo, this._supabase)
    : super(const UserProgressState());

  final UserProgressRepository _repo;
  final SupabaseClient _supabase;

  RealtimeChannel? _channel;

  /// Initial load
  Future<void> load() async {
    emit(const UserProgressState(isLoading: true));

    try {
      final progress = await _repo.getUserProgress();
      emit(UserProgressState(progress: progress));
      _initRealtime(progress.userId);
    } catch (e) {
      log('🔴 Error loading user progress: $e');
      String errorMessage = 'errors_general';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(UserProgressState(error: errorMessage));
    }
  }

  /// Manual refresh (after activities)
  Future<void> refresh() async {
    final progress = await _repo.getUserProgress();
    emit(UserProgressState(progress: progress));
  }

  // --------------------
  // Realtime subscription
  // --------------------
  void _initRealtime(String userId) {
    _channel = _supabase
        .channel('user_progress_$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'user_progress',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            final newData = payload.newRecord;
            emit(UserProgressState(progress: UserProgress.fromJson(newData)));
          },
        )
        .subscribe();
  }

  @override
  Future<void> close() {
    _channel?.unsubscribe();
    return super.close();
  }
}
