import 'package:furqan/features/user_data/models/daily_challenge_model.dart';

/// Model for a single challenge progress within a day
class ChallengeProgress {
  final int challengeId;
  final int completed;
  final DailyChallengeModel challenge;

  ChallengeProgress({
    required this.challengeId,
    required this.completed,
    required this.challenge,
  });

  factory ChallengeProgress.fromJson(
    Map<String, dynamic> json,
    DailyChallengeModel challenge,
  ) {
    return ChallengeProgress(
      challengeId: json['challenge_id'] as int? ?? 0,
      completed: json['completed'] as int? ?? 0,
      challenge: challenge,
    );
  }

  Map<String, dynamic> toJson() {
    return {'challenge_id': challengeId, 'completed': completed};
  }

  ChallengeProgress copyWith({
    int? challengeId,
    int? completed,
    DailyChallengeModel? challenge,
  }) {
    return ChallengeProgress(
      challengeId: challengeId ?? this.challengeId,
      completed: completed ?? this.completed,
      challenge: challenge ?? this.challenge,
    );
  }
}

/// Model for user's daily challenges for a specific date
class UserDailyChallenge {
  final String id;
  final String userId;
  final DateTime date;
  final List<ChallengeProgress> challenges;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserDailyChallenge({
    required this.id,
    required this.userId,
    required this.date,
    required this.challenges,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserDailyChallenge.fromJson(
    Map<String, dynamic>? json,
    List<DailyChallengeModel> allChallenges,
  ) {
    final challengesJson = json?['challenges'] as List<dynamic>? ?? [];

    final challengeProgressList = challengesJson.map((item) {
      final challengeId = item['challenge_id'] as int;
      final challenge = allChallenges.firstWhere(
        (c) => c.id == challengeId,
        orElse: () => throw Exception('Challenge $challengeId not found'),
      );
      return ChallengeProgress.fromJson(
        item as Map<String, dynamic>,
        challenge,
      );
    }).toList();

    return UserDailyChallenge(
      id: json?['id'] as String? ?? '',
      userId: json?['user_id'] as String? ?? '',
      date: DateTime.parse(
        json?['date'] as String? ?? DateTime.now().toIso8601String(),
      ),
      challenges: challengeProgressList,
      createdAt: DateTime.parse(
        json?['created_at'] as String? ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json?['updated_at'] as String? ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'date': date.toIso8601String().split('T')[0], // Date only
      'challenges': challenges.map((c) => c.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Update progress for a specific challenge
  UserDailyChallenge updateChallengeProgress(
    int challengeId,
    int newCompleted,
  ) {
    final updatedChallenges = challenges.map((progress) {
      if (progress.challengeId == challengeId) {
        return progress.copyWith(completed: newCompleted);
      }
      return progress;
    }).toList();

    return UserDailyChallenge(
      id: id,
      userId: userId,
      date: date,
      challenges: updatedChallenges,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  /// Check if all challenges are completed
  bool get allCompleted {
    return challenges.every((p) => p.completed >= p.challenge.target);
  }

  /// Get completion rate (0-100)
  double get completionRate {
    if (challenges.isEmpty) return 0;
    final completed = challenges
        .where((p) => p.completed >= p.challenge.target)
        .length;
    return (completed / challenges.length) * 100;
  }
}
