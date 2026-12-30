import 'daily_challenge_meta.dart';
import 'daily_challenge_progress.dart';

class DailyChallengeView {
  final DailyChallengeMeta meta;
  final DailyChallengeProgress progress;

  const DailyChallengeView({required this.meta, required this.progress});

  factory DailyChallengeView.fromJson(Map<String, dynamic> json) {
    return DailyChallengeView(
      meta: DailyChallengeMeta.fromJson(json),
      progress: DailyChallengeProgress.fromJson(json),
    );
  }

  Map<String, dynamic> toJson() {
    return {...meta.toJson(), ...progress.toJson()};
  }
}
