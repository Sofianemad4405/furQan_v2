import 'package:furqan/core/models/main_models/user_progress.dart';

abstract class UserProgressRepository {
  Future<UserProgress> getUserProgress();
}
