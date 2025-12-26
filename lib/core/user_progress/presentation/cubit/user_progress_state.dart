import 'package:furqan/core/models/main_models/user_progress.dart';

class UserProgressState {
  final bool isLoading;
  final UserProgress? progress;
  final String? error;

  const UserProgressState({this.isLoading = false, this.progress, this.error});
}
