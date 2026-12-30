import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:furqan/core/services/prefs.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this.prefs, required this.clearData, required this.resetDependencies}) : super(AuthInitial());

  final Prefs prefs;
  final Future<void> Function() clearData;
  final Future<void> Function() resetDependencies;

  /// Deletes the local account data and clears all user-related information.
  /// This essentially 'signs out' the user in this local-only version.
  Future<void> deleteAccount() async {
    try {
      emit(DeleteAccountLoading());
      log('🗑️ Deleting local account data...');

      // Clear preferences (user name, email, photo, etc.)
      await prefs.clear();

      // Clear all local database user data (streaks, progress, etc.)
      await clearData();

      // Reset user dependencies to 'local_user' for fresh start
      await resetDependencies();

      log('✅ Account data deleted successfully');
      emit(DeleteAccountSuccess());
    } catch (e) {
      log('🔴 Error deleting account data: $e');
      emit(DeleteAccountError(e.toString()));
    }
  }

  /// Since this is a local-only app now, we might not need formal login.
  /// But we keep isLoggedIn check for app flow consistency.
  Future<bool> isLoggedIn() async {
    return await prefs.isLoggedIn();
  }
}
