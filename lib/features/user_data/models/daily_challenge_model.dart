class DailyChallengeModel {
  final int id;
  final String title;
  final String description;
  final String titleAr;
  final String descriptionAr;
  final String icon;
  final int target;
  DailyChallengeModel({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.description,
    required this.descriptionAr,
    required this.icon,
    required this.target,
  });

  factory DailyChallengeModel.fromJson(Map<String, dynamic> json) {
    return DailyChallengeModel(
      title: json['title'] as String? ?? '',
      titleAr: json['title_ar'] as String? ?? '',
      icon: json['icon'] as String? ?? '',
      description: json['description'] as String? ?? '',
      descriptionAr: json['description_ar'] as String? ?? '',
      target: json['target'] as int? ?? 0,
      id: json['id'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'icon': icon,
      'description': description,
      'title_ar': titleAr,
      'description_ar': descriptionAr,
      'target': target,
      'id': id,
    };
  }
}

// INSERT INTO daily_challenges (title, description, title_ar, description_ar, icon, target) VALUES
