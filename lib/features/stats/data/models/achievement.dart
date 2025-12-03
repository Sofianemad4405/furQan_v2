class Achievement {
  final int id;
  final String title;
  final String description;
  final String titleAr;
  final String descriptionAr;
  final String icon;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.titleAr,
    required this.descriptionAr,
    required this.icon,
  });
  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      titleAr: json['title_ar'] as String,
      descriptionAr: json['description_ar'] as String,
      icon: json['icon'] as String,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'title_ar': titleAr,
      'description_ar': descriptionAr,
      'icon': icon,
    };
  }
}
