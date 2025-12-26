class DailyChallengeProgress {
  final int challengeId;
  final int progress;
  final int target;

  const DailyChallengeProgress({
    required this.challengeId,
    required this.progress,
    required this.target,
  });

  bool get isCompleted => progress >= target;

  factory DailyChallengeProgress.fromJson(Map<String, dynamic> json) {
    return DailyChallengeProgress(
      challengeId: json['challenge_id'],
      progress: json['completed'] ?? 0,
      target: json['target'] ?? 0,
    );
  }
}
