class ChallengeProgress {
  final int challengeId;
  final int progress;
  final int target;
  final bool completed;

  ChallengeProgress({
    required this.challengeId,
    required this.progress,
    required this.target,
    required this.completed,
  });

  factory ChallengeProgress.fromJson(Map<String, dynamic> json) {
    return ChallengeProgress(
      challengeId: json['challenge_id'],
      progress: json['progress'],
      target: json['target'],
      completed: json['completed'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'challenge_id': challengeId,
      'progress': progress,
      'target': target,
      'completed': completed,
    };
  }
}
