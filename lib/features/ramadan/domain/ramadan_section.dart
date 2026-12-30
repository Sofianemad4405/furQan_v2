/// Model representing a single section/entry within a Ramadan content file.
class RamadanSection {
  final String titleAr;
  final String titleEn;
  final String contentAr;
  final String contentEn;

  const RamadanSection({
    required this.titleAr,
    required this.titleEn,
    required this.contentAr,
    required this.contentEn,
  });

  factory RamadanSection.fromJson(Map<String, dynamic> json) {
    return RamadanSection(
      titleAr: (json['number'] as String?) ?? '',
      titleEn: (json['number-en'] as String?) ?? '',
      contentAr: (json['label'] as String?) ?? (json['text'] as String?) ?? '',
      contentEn:
          (json['label-en'] as String?) ?? (json['text-en'] as String?) ?? '',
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

  /// Returns title based on current locale.
  /// Falls back to Arabic if English is empty.
  String getTitle(bool isArabic) {
    if (isArabic) return titleAr;
    if (titleEn.trim().isNotEmpty) return titleEn;
    return titleAr;
  }

  // Backward compatibility getter
  String get title => titleAr;
}

/// Model representing a Ramadan content category (one JSON file).
class RamadanCategory {
  final String fileName;
  final String displayNameAr;
  final String displayNameEn;
  final List<RamadanSection> sections;

  const RamadanCategory({
    required this.fileName,
    required this.displayNameAr,
    required this.displayNameEn,
    required this.sections,
  });

  // Getter for backward compatibility (defaults to Arabic)
  String get displayName => displayNameAr;

  String getDisplayName(bool isArabic) {
    if (isArabic) return displayNameAr;
    if (displayNameEn.trim().isNotEmpty) return displayNameEn;
    return displayNameAr;
  }
}
