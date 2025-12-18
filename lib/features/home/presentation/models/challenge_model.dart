// enum ChallengeType { reading, duas, dhikr, charity, prayer }

// class Challenge {
//   final String id;
//   final ChallengeType type;
//   final String title;
//   final String description;
//   int current;
//   final int target;
//   final int reward;
//   bool completed;

//   Challenge({
//     required this.id,
//     required this.type,
//     required this.title,
//     required this.description,
//     required this.current,
//     required this.target,
//     required this.reward,
//     required this.completed,
//   });

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'type': type.toString(),
//       'title': title,
//       'description': description,
//       'current': current,
//       'target': target,
//       'reward': reward,
//       'completed': completed,
//     };
//   }

//   factory Challenge.fromJson(Map<String, dynamic> json) {
//     return Challenge(
//       id: json['id'],
//       type: ChallengeType.values.firstWhere(
//         (e) => e.toString() == json['type'],
//         orElse: () => ChallengeType.reading,
//       ),
//       title: json['title'],
//       description: json['description'],
//       current: json['current'],
//       target: json['target'],
//       reward: json['reward'],
//       completed: json['completed'],
//     );
//   }
// }
