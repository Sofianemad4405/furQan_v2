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
      challengeId: json['challenge_id'] ?? json['id'] ?? 0,
      progress: json['completed'] ?? json['progress'] ?? 0,
      target: json['target'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'challenge_id': challengeId,
      'completed': progress,
      'target': target,
    };
  }
}
