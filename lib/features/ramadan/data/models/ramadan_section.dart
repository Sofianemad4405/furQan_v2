/// Model representing a single section/entry within a Ramadan content file.
class RamadanSection {
  final String title;
  final String contentAr;
  final String contentEn;

  const RamadanSection({
    required this.title,
    required this.contentAr,
    required this.contentEn,
  });

  factory RamadanSection.fromJson(Map<String, dynamic> json) {
    return RamadanSection(
      title: (json['number'] as String?) ?? '',
      contentAr: (json['label'] as String?) ?? '',
      contentEn: (json['text'] as String?) ?? '',
    );
  }

  /// Returns content based on current locale.
  /// Falls back to Arabic if English is empty.
  String getContent(bool isArabic) {
    if (isArabic) return contentAr;
    if (contentEn.trim().isNotEmpty) return contentEn;
    // Fallback: show Arabic content if English not available
    return contentAr;
  }
}

/// Model representing a Ramadan content category (one JSON file).
class RamadanCategory {
  final String fileName;
  final String displayName;
  final List<RamadanSection> sections;

  const RamadanCategory({
    required this.fileName,
    required this.displayName,
    required this.sections,
  });
}
