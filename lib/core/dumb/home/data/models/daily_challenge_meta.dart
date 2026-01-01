class DailyChallengeMeta {
  final int id;
  final String title;
  final String titleAr;
  final String description;
  final String descriptionAr;
  final String icon;
  final int target;
  final String type;

  const DailyChallengeMeta({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.description,
    required this.descriptionAr,
    required this.icon,
    required this.target,
    required this.type,
  });

  /// Get title based on locale
  String localizedTitle(bool isArabic) {
    if (isArabic && titleAr.isNotEmpty) {
      return titleAr;
    }
    return title;
  }

  /// Get description based on locale
  String localizedDescription(bool isArabic) {
    if (isArabic && descriptionAr.isNotEmpty) {
      return descriptionAr;
    }
    return description;
  }

  factory DailyChallengeMeta.fromJson(Map<String, dynamic> json) {
    return DailyChallengeMeta(
      id: json['challenge_id'] ?? json['id'],
      title: json['title'] ?? '',
      titleAr: json['title_ar'] ?? '',
      description: json['description'] ?? '',
      descriptionAr: json['description_ar'] ?? '',
      icon: json['icon'] ?? '',
      target: json['target'] ?? 0,
      type: json['type'] ?? 'generic',
    );
  }
}
