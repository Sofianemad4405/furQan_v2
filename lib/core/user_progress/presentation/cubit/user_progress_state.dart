import 'package:equatable/equatable.dart';
import 'package:furqan/core/models/main_models/user_progress.dart';

class UserProgressState extends Equatable {
  final bool isLoading;
  final UserProgress? progress;
  final String? error;

  const UserProgressState({this.isLoading = false, this.progress, this.error});

  UserProgressState copyWith({
    bool? isLoading,
    UserProgress? progress,
    String? error,
  }) {
    return UserProgressState(
      isLoading: isLoading ?? this.isLoading,
      progress: progress ?? this.progress,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [isLoading, progress, error];
}
